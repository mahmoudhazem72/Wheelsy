// ============================================================
//  ws_client_service.dart
//  Wheelsy — Optional WebSocket Monitoring Client
// ============================================================
//
//  PURPOSE
//  ───────
//  This service is MONITORING ONLY.
//  It never controls the wheelchair.
//  The ESP32 is controlled exclusively by AiCoordinatorService
//  via BleService.
//
//  Use this service to:
//    • Stream AI decisions to a caregiver dashboard
//    • Log events for later analysis
//    • Display real-time status on a remote UI
//
//  If the server is unreachable or the socket disconnects:
//    → Wheelchair behaviour is completely unchanged.
//    → BLE and AI coordination continue as normal.
//    → This service silently re-attempts connection in background.
//
//  MESSAGE FORMAT (JSON)
//  ─────────────────────
//  To server:
//    { "type": "ble_command",   "char": "F", "reason": "ASR command" }
//    { "type": "asr_result",   "command": "Forward", "raw": "go straight" }
//    { "type": "vision_result","obstacleDetected": true, "zone": "centre" }
//
//  From server (optional server-side logging/ack only):
//    { "type": "ack", "msg": "received" }
// ============================================================

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WsClientService {
  // ── Singleton ──────────────────────────────────────────────
  static final WsClientService _instance = WsClientService._internal();
  factory WsClientService() => _instance;
  WsClientService._internal();

  // ── Configuration ─────────────────────────────────────────
  /// WebSocket server URL.  Change to your laptop/server IP when demoing.
  /// Example: 'ws://192.168.1.100:8765'
  static const String _serverUrl = 'ws://192.168.1.100:8765';

  /// How long to wait before re-attempting a failed connection (seconds).
  static const int _reconnectDelaySeconds = 5;

  // ── Internal state ─────────────────────────────────────────
  WebSocketChannel? _channel;
  bool _connected = false;
  bool _shouldConnect = false;
  Timer? _reconnectTimer;
  StreamSubscription? _subscription;

  // ── Public streams ─────────────────────────────────────────
  final _connectionController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _connectionController.stream;
  bool get isConnected => _connected;

  // ── Logger ─────────────────────────────────────────────────
  void _log(String msg) => debugPrint('[WsClient] $msg');

  // ══════════════════════════════════════════════════════════
  //  PUBLIC API
  // ══════════════════════════════════════════════════════════

  /// Start the WebSocket client.  Call once from PatientHome.initState().
  /// Safe to call multiple times.
  void connect() {
    if (_shouldConnect) return;
    _shouldConnect = true;
    _attemptConnect();
  }

  /// Stop client and cancel reconnect attempts.
  void disconnect() {
    _shouldConnect = false;
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close();
    _channel = null;
    if (_connected) {
      _connected = false;
      _connectionController.add(false);
    }
  }

  // ── Monitoring send helpers ────────────────────────────────
  // All methods are no-ops when disconnected — monitoring is optional.

  /// Send a BLE command log event to the dashboard.
  void logBleCommand(String char, {String reason = ''}) {
    _send({'type': 'ble_command', 'char': char, 'reason': reason});
  }

  /// Send ASR recognition result to the dashboard.
  void logAsrResult(String canonicalCommand, {String raw = ''}) {
    _send({'type': 'asr_result', 'command': canonicalCommand, 'raw': raw});
  }

  /// Send YOLO detection summary to the dashboard.
  void logVisionResult({required bool obstacleDetected, String zone = ''}) {
    _send({
      'type': 'vision_result',
      'obstacleDetected': obstacleDetected,
      'zone': zone,
    });
  }

  /// Send coordinator state snapshot to the dashboard.
  void logCoordinatorState({
    String? sentCommand,
    bool obstacleDetected = false,
    String obstacleZone = '',
    String? voiceCommand,
    String? overrideReason,
  }) {
    _send({
      'type': 'coordinator_state',
      'sentCommand': sentCommand,
      'obstacleDetected': obstacleDetected,
      'obstacleZone': obstacleZone,
      'voiceCommand': voiceCommand,
      'overrideReason': overrideReason,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void dispose() {
    disconnect();
    _connectionController.close();
  }

  // ══════════════════════════════════════════════════════════
  //  PRIVATE
  // ══════════════════════════════════════════════════════════

  void _attemptConnect() {
    if (!_shouldConnect) return;

    _log('Attempting connection to $_serverUrl ...');

    try {
      _subscription?.cancel();
      _subscription = null;

      _channel = WebSocketChannel.connect(Uri.parse(_serverUrl));
      
      _subscription = _channel!.stream.listen(
        _onMessage,
        onDone: _onDisconnected,
        onError: (e) {
          _log('WebSocket error: $e');
          _onDisconnected();
        },
      );

      _connected = true;
      _connectionController.add(true);
      _log('Connected to $_serverUrl');
    } catch (e) {
      _log('Connection failed: $e');
      _scheduleReconnect();
    }
  }

  void _onMessage(dynamic data) {
    // Server may send acks or control messages — handle here if needed.
    _log('Server message: $data');
  }

  void _onDisconnected() {
    if (!_connected) return;
    _connected = false;
    _connectionController.add(false);
    _log('Disconnected from server.');
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (!_shouldConnect) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(
      Duration(seconds: _reconnectDelaySeconds),
      _attemptConnect,
    );
    _log('Reconnect scheduled in ${_reconnectDelaySeconds}s');
  }

  void _send(Map<String, dynamic> payload) {
    if (!_connected || _channel == null) return; // Monitoring is optional
    try {
      final encoded = jsonEncode(payload);
      _channel!.sink.add(encoded);
    } catch (e) {
      _log('Send error: $e');
    }
  }
}
