import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'asr_backend.dart';
import 'vosk_asr_backend.dart';
import 'stt_asr_backend.dart';

export 'asr_backend.dart' show AsrResult;

/// Platform-aware ASR facade.
/// - Android → VoskAsrBackend (offline, PCM-based)
/// - iOS     → SttAsrBackend  (Apple native speech engine)
class AsrService {
  late final AsrBackend _backend;
  final bool _isIos = Platform.isIOS;

  bool get isInitialized => _backend.isInitialized;
  Stream<double> get downloadProgress => _backend.downloadProgress;

  Function(AsrResult result)? onResult;
  Function(String error)? onError;

  AsrService() {
    if (Platform.isIOS) {
      final ios = SttAsrBackend();
      ios.onResult = (r) => onResult?.call(r);
      ios.onError = (e) => onError?.call(e);
      _backend = ios;
    } else {
      final vosk = VoskAsrBackend();
      vosk.onResult = (r) => onResult?.call(r);
      vosk.onError = (e) => onError?.call(e);
      _backend = vosk;
    }
  }

  Future<void> initialize() async {
    await _backend.initialize();
    // On iOS, immediately start the native listener
    if (_isIos && _backend is SttAsrBackend) {
      (_backend as SttAsrBackend).startListening();
    }
  }

  /// Feed raw PCM bytes — only meaningful on Android (Vosk).
  /// On iOS this is a no-op since audio is captured natively.
  void processChunk(Uint8List pcm16Bytes) {
    _backend.processChunk(pcm16Bytes);
  }

  void resetStream() {
    _backend.resetStream();
  }

  Future<void> dispose() async {
    if (_isIos && _backend is SttAsrBackend) {
      (_backend as SttAsrBackend).stopListening();
    }
    await _backend.dispose();
  }
}
