import 'dart:typed_data';
import 'dart:io';
import 'dart:async';

/// Result from any ASR backend
class AsrResult {
  final String text;
  final bool isEndpoint;
  const AsrResult({required this.text, required this.isEndpoint});
}

/// Abstract interface for ASR backends
abstract class AsrBackend {
  Stream<double> get downloadProgress;
  bool get isInitialized;

  Future<void> initialize();
  void processChunk(Uint8List pcm16Bytes);
  void resetStream();
  Future<void> dispose();
}
