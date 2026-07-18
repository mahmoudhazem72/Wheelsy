import 'dart:async';
import 'dart:typed_data';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'asr_backend.dart';

/// iOS backend using Apple's native offline speech engine via speech_to_text.
class SttAsrBackend implements AsrBackend {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _initialized = false;

  @override
  bool get isInitialized => _initialized;

  // No downloading needed on iOS — just a dummy stream
  final StreamController<double> _progressCtrl =
      StreamController<double>.broadcast();
  @override
  Stream<double> get downloadProgress => _progressCtrl.stream;

  Function(AsrResult)? onResult;
  Function(String)? onError;

  @override
  Future<void> initialize() async {
    try {
      final available = await _speech.initialize(
        onError: (e) => onError?.call(e.errorMsg),
        onStatus: (s) {
          // When Apple ends the session (timeout ~60s or silence ~3-5s),
          // immediately restart so the patient's wheelchair is ALWAYS listening.
          if (s == stt.SpeechToText.doneStatus ||
              s == stt.SpeechToText.notListeningStatus) {
            // Small delay to avoid hammering the OS if it keeps failing
            Future.delayed(const Duration(milliseconds: 250), () {
              if (_initialized) startListening();
            });
          }
        },
      );
      if (available) {
        _initialized = true;
      } else {
        onError?.call('Speech recognition not available on this device');
      }
    } catch (e) {
      onError?.call(e.toString());
    }
  }

  /// On iOS we use the native listener — raw PCM chunks are not needed.
  @override
  void processChunk(Uint8List pcm16Bytes) {
    // No-op: on iOS audio is fed natively by speech_to_text, not via PCM
  }

  /// Start the native Apple speech listener.
  void startListening() {
    if (!_initialized) return;
    _speech.listen(
      onResult: (r) {
        if (r.recognizedWords.isNotEmpty) {
          onResult?.call(AsrResult(
            text: r.recognizedWords,
            isEndpoint: r.finalResult,
          ));
        }
      },
      listenMode: stt.ListenMode.dictation,
      cancelOnError: false,
      partialResults: true,
    );
  }

  /// Stop the native listener.
  void stopListening() {
    _speech.stop();
  }

  @override
  void resetStream() {
    _speech.cancel();
    startListening();
  }

  @override
  Future<void> dispose() async {
    _initialized = false;
    _speech.cancel();
    await _progressCtrl.close();
  }
}
