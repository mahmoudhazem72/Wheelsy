// ============================================================
//  ai_coordinator_service.dart
//  Wheelsy — AI Coordination Layer (ML Kit + Vosk edition)
// ============================================================
//
//  ARCHITECTURE
//  ─────────────────────────────────────────
//  VoiceRecognitionService ─┐
//                           ├─► AiCoordinatorService ──► BleService ──► ESP32
//  VisionDetectionService ──┘
//
//  This is the SINGLE source of truth for every BLE write.
//  Neither Voice nor Vision may write to BleService directly.
//
//  PRIORITY ORDER (highest → lowest)
//  1. Emergency Stop    — always wins, sent immediately
//  2. Obstacle Detected — overrides Forward with Stop
//  3. Voice Command     — set by VoiceRecognitionService
//
//  DEDUPLICATION
//  • Stop ('S') is NEVER deduplicated.
//  • All other commands are suppressed if identical to the last
//    sent command within a 300ms window.
//  • Voice ASR-level deduplication (500ms) sits in VoiceRecognitionService.
// ============================================================

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'ble_service.dart';
import '../../Features/vision_detection/data/vision_detection_service.dart';

// ── Obstacle zone ──────────────────────────────────────────────────────────
enum ObstacleZone { left, centre, right, none }

// ── Coordinator state exposed to UI ────────────────────────────────────────
class CoordinatorState {
  final String? lastSentCommand;
  final bool obstacleDetected;
  final ObstacleZone obstacleZone;
  final String? latestVoiceCommand;
  final String? overrideReason;

  const CoordinatorState({
    this.lastSentCommand,
    this.obstacleDetected = false,
    this.obstacleZone = ObstacleZone.none,
    this.latestVoiceCommand,
    this.overrideReason,
  });

  CoordinatorState copyWith({
    String? lastSentCommand,
    bool? obstacleDetected,
    ObstacleZone? obstacleZone,
    String? latestVoiceCommand,
    String? overrideReason,
    bool clearOverride = false,
    bool clearVoice = false,
  }) {
    return CoordinatorState(
      lastSentCommand: lastSentCommand ?? this.lastSentCommand,
      obstacleDetected: obstacleDetected ?? this.obstacleDetected,
      obstacleZone: obstacleZone ?? this.obstacleZone,
      latestVoiceCommand:
          clearVoice ? null : (latestVoiceCommand ?? this.latestVoiceCommand),
      overrideReason:
          clearOverride ? null : (overrideReason ?? this.overrideReason),
    );
  }
}

// ── Main coordinator ────────────────────────────────────────────────────────
class AiCoordinatorService {
  // ── Singleton ──────────────────────────────────────────────────────────────
  static final AiCoordinatorService _instance =
      AiCoordinatorService._internal();
  factory AiCoordinatorService() => _instance;
  AiCoordinatorService._internal();

  // ── BLE dedup window (ms) ─────────────────────────────────────────────────
  static const int _bleDedupMs = 300;

  // ── Latest-state variables (no queues — newest wins) ──────────────────────
  String? _latestVoiceCommand;
  bool _obstacleDetected = false;
  ObstacleZone _obstacleZone = ObstacleZone.none;
  String? _lastSentCommand;
  int _lastSentTimeMs = 0;

  // ── Public state stream ────────────────────────────────────────────────────
  final _stateController = StreamController<CoordinatorState>.broadcast();
  Stream<CoordinatorState> get stateStream => _stateController.stream;

  // ── Public read-only accessors ─────────────────────────────────────────────
  bool get obstacleDetected => _obstacleDetected;
  String? get lastSentCommand => _lastSentCommand;
  String? get latestVoiceCommand => _latestVoiceCommand;

  void _log(String msg) => debugPrint('[AiCoordinator] $msg');

  // ══════════════════════════════════════════════════════════
  //  PUBLIC API
  // ══════════════════════════════════════════════════════════

  // ── 1. Voice command input ─────────────────────────────────────────────────
  void onVoiceCommand(String command) {
    if (command == 'S') {
      _log('🛑 Emergency Stop from Voice — bypassing all guards');
      _latestVoiceCommand = 'S';
      _sendToBle('S', reason: 'voice emergency stop');
      return;
    }
    _latestVoiceCommand = command;
    _log('🎤 Voice command: $command');
    _evaluate();
  }

  // ── 2. Vision input from VisionDetectionService ────────────────────────────
  void onVisionDetections(ObstacleResult result) {
    final prevDetected = _obstacleDetected;
    final prevZone = _obstacleZone;

    // Map ObstacleResult zone string to enum
    _obstacleDetected = result.detected;
    _obstacleZone = _zoneFromString(result.zone);

    // Only re-evaluate when obstacle state actually changes
    if (_obstacleDetected != prevDetected || _obstacleZone != prevZone) {
      _log('🔭 Obstacle state → detected=$_obstacleDetected zone=$_obstacleZone');
      _evaluate();
    }
  }

  // ── 3. Emergency stop ──────────────────────────────────────────────────────
  void emergencyStop({String reason = 'app emergency'}) {
    _log('🚨 Emergency stop: $reason');
    _latestVoiceCommand = 'S';
    _sendToBle('S', reason: reason);
  }

  // ── 4. Clear voice (mic off) ───────────────────────────────────────────────
  void clearVoiceCommand() {
    _latestVoiceCommand = null;
    if (!_obstacleDetected) {
      _sendToBle('S', reason: 'mic off');
    }
    _pushState();
  }

  // ── 5. Dispose ─────────────────────────────────────────────────────────────
  void dispose() {
    _stateController.close();
  }

  // ══════════════════════════════════════════════════════════
  //  PRIVATE LOGIC
  // ══════════════════════════════════════════════════════════

  void _evaluate() {
    final cmd = _latestVoiceCommand;

    // Full decision matrix:
    if (_obstacleZone == ObstacleZone.centre && cmd == 'F') {
      // Forward + centre obstacle → Stop
      _log('⚠️  Centre obstacle — overriding Forward with Stop');
      _sendToBle('S', reason: 'obstacle in ${_obstacleZone.name}');
      return;
    }

    if (_obstacleZone == ObstacleZone.right && cmd == 'R') {
      // Right + right obstacle → Stop
      _log('⚠️  Right obstacle — blocking Right turn');
      _sendToBle('S', reason: 'obstacle on right');
      return;
    }

    if (_obstacleZone == ObstacleZone.left && cmd == 'L') {
      // Left + left obstacle → Stop
      _log('⚠️  Left obstacle — blocking Left turn');
      _sendToBle('S', reason: 'obstacle on left');
      return;
    }

    if (cmd != null) {
      _sendToBle(cmd, reason: 'voice command');
    }

    if (cmd == null && !_obstacleDetected && _lastSentCommand == 'S') {
      _log('ℹ️  Obstacle cleared, no pending voice — staying stopped (safe)');
      _pushState();
    }
  }

  ObstacleZone _zoneFromString(String zone) {
    switch (zone) {
      case 'center':
        return ObstacleZone.centre;
      case 'left':
        return ObstacleZone.left;
      case 'right':
        return ObstacleZone.right;
      default:
        return ObstacleZone.none;
    }
  }

  // ── BLE write with time-based deduplication ────────────────────────────────
  void _sendToBle(String command, {required String reason}) {
    // Stop is safety-critical — always send immediately, no dedup.
    if (command == 'S') {
      _log('📡 BLE → S [force-sent, reason: $reason]');
      _lastSentCommand = 'S';
      _lastSentTimeMs = DateTime.now().millisecondsSinceEpoch;
      BleService().sendPayload([command.codeUnitAt(0)]);
      _pushState(sentCommand: command, overrideReason: reason != 'voice command' ? reason : null);
      return;
    }

    // Time-based dedup gate
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final elapsed = nowMs - _lastSentTimeMs;

    if (command == _lastSentCommand && elapsed < _bleDedupMs) {
      _log('♻️  Dedup: "$command" suppressed (${elapsed}ms < ${_bleDedupMs}ms)');
      return;
    }

    _log('📡 BLE → $command [reason: $reason]');
    _lastSentCommand = command;
    _lastSentTimeMs = nowMs;
    BleService().sendPayload([command.codeUnitAt(0)]);
    _pushState(sentCommand: command);
  }

  void _pushState({String? sentCommand, String? overrideReason}) {
    if (_stateController.isClosed) return;
    _stateController.add(CoordinatorState(
      lastSentCommand: sentCommand ?? _lastSentCommand,
      obstacleDetected: _obstacleDetected,
      obstacleZone: _obstacleZone,
      latestVoiceCommand: _latestVoiceCommand,
      overrideReason: overrideReason,
    ));
  }
}
