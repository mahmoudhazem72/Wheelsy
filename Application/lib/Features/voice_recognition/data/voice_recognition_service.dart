import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:vosk_flutter/vosk_flutter.dart';
import '../../../Core/services/ai_coordinator_service.dart';

abstract class VoiceRecognitionService {
  Future<void> initialize();
  Future<void> startListening();
  Future<void> stopListening();
  Stream<String> get partialResultsStream;
  Stream<String> get finalResultsStream;
  bool get isInitialized;
  bool get isListening;
  void dispose();
}

class VoiceRecognitionServiceImpl implements VoiceRecognitionService {
  final VoskFlutterPlugin _vosk = VoskFlutterPlugin.instance();
  Model? _model;
  Recognizer? _recognizer;
  SpeechService? _speechService;

  bool _initialized = false;
  bool _listening = false;

  final _partialController = StreamController<String>.broadcast();
  final _finalController = StreamController<String>.broadcast();

  StreamSubscription? _partialSubscription;
  StreamSubscription? _resultSubscription;

  // ASR-level deduplication properties
  String? _lastCommand;
  int _lastCommandTime = 0;
  static const int _commandCooldownMs = 500;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isListening => _listening;

  @override
  Stream<String> get partialResultsStream => _partialController.stream;

  @override
  Stream<String> get finalResultsStream => _finalController.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      debugPrint('[VoiceRecognition] Loading Vosk model...');
      
      // We will look for the lightweight English model zipped in assets.
      final modelPath = await ModelLoader().loadFromAssets(
        'assets/ai_model/speech_model/vosk-model-small-en-us-0.15.zip',
      );
      
      _model = await _vosk.createModel(modelPath);
      _recognizer = await _vosk.createRecognizer(
        model: _model!,
        sampleRate: 16000,
      );
      
      _initialized = true;
      debugPrint('[VoiceRecognition] Vosk Model loaded successfully ✅');
    } catch (e) {
      debugPrint('[VoiceRecognition] Initialization error: $e');
      rethrow;
    }
  }

  @override
  Future<void> startListening() async {
    if (!_initialized || _recognizer == null) {
      throw StateError('VoiceRecognitionService must be initialized before listening.');
    }

    if (_listening) return;

    try {
      debugPrint('[VoiceRecognition] Starting speech service...');
      _speechService = await _vosk.initSpeechService(_recognizer!);
      
      _partialSubscription = _speechService!.onPartial().listen((jsonStr) {
        final parsed = jsonDecode(jsonStr);
        final partialText = parsed['partial'] as String? ?? '';
        if (partialText.isNotEmpty) {
          _partialController.add(partialText);
          _processTranscript(partialText, isFinal: false);
        }
      });

      _resultSubscription = _speechService!.onResult().listen((jsonStr) {
        final parsed = jsonDecode(jsonStr);
        final text = parsed['text'] as String? ?? '';
        if (text.isNotEmpty) {
          _finalController.add(text);
          _processTranscript(text, isFinal: true);
        }
      });

      await _speechService!.start();
      _listening = true;
      debugPrint('[VoiceRecognition] Listening started 🎤');
    } catch (e) {
      debugPrint('[VoiceRecognition] Start listening failed: $e');
      rethrow;
    }
  }

  @override
  Future<void> stopListening() async {
    if (!_listening) return;

    try {
      debugPrint('[VoiceRecognition] Stopping speech service...');
      _partialSubscription?.cancel();
      _resultSubscription?.cancel();
      await _speechService?.stop();
      _speechService = null;
      _listening = false;
      
      // Notify coordinator that voice input has stopped
      AiCoordinatorService().clearVoiceCommand();
      debugPrint('[VoiceRecognition] Listening stopped 🛑');
    } catch (e) {
      debugPrint('[VoiceRecognition] Stop listening failed: $e');
      rethrow;
    }
  }

  /// Parses transcript text, extracts wheelchair commands, and applies cooldown deduplication.
  void _processTranscript(String text, {required bool isFinal}) {
    final lowerText = text.toLowerCase().trim();
    
    // Command keyword matching
    String? matchedCommand;
    if (lowerText.contains('stop')) {
      matchedCommand = 'S';
    } else if (lowerText.contains('forward') || lowerText.contains('go straight')) {
      matchedCommand = 'F';
    } else if (lowerText.contains('backward') || lowerText.contains('go back')) {
      matchedCommand = 'B';
    } else if (lowerText.contains('left') || lowerText.contains('turn left')) {
      matchedCommand = 'L';
    } else if (lowerText.contains('right') || lowerText.contains('turn right')) {
      matchedCommand = 'R';
    }

    if (matchedCommand == null) return;

    // Apply deduplication logic:
    // 1. 'S' (Stop) is safety-critical and ALWAYS sent immediately.
    // 2. Other commands are ignored if they match the previous command sent within 500ms.
    if (matchedCommand == 'S') {
      _lastCommand = 'S';
      _lastCommandTime = DateTime.now().millisecondsSinceEpoch;
      AiCoordinatorService().onVoiceCommand('S');
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - _lastCommandTime;

    if (matchedCommand == _lastCommand && elapsed < _commandCooldownMs) {
      debugPrint('[VoiceRecognition] Duplicate voice command "$matchedCommand" ignored (cooldown: ${elapsed}ms)');
      return;
    }

    _lastCommand = matchedCommand;
    _lastCommandTime = now;
    
    debugPrint('[VoiceRecognition] Dispatched voice command: $matchedCommand (isFinal: $isFinal)');
    AiCoordinatorService().onVoiceCommand(matchedCommand);
  }

  @override
  void dispose() {
    stopListening();
    _partialController.close();
    _finalController.close();
  }
}
