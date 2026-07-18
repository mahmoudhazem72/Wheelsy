import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vosk_flutter/vosk_flutter.dart';
import 'asr_backend.dart';

/// Android-only Vosk backend with model auto-download.
class VoskAsrBackend implements AsrBackend {
  bool _initialized = false;
  Recognizer? _recognizer;
  Model? _model;
  VoskFlutterPlugin? _vosk;

  @override
  bool get isInitialized => _initialized;

  final StreamController<double> _progressCtrl =
      StreamController<double>.broadcast();
  @override
  Stream<double> get downloadProgress => _progressCtrl.stream;

  Function(AsrResult)? onResult;
  Function(String)? onError;

  @override
  Future<void> initialize() async {
    try {
      _vosk = VoskFlutterPlugin.instance();
      final appDir = await getApplicationDocumentsDirectory();
      final modelDir =
          Directory('${appDir.path}/vosk-model-small-en-us-0.15');

      if (!await modelDir.exists()) {
        await _downloadAndExtract(appDir.path);
      }

      _model = await _vosk!.createModel(modelDir.path);
      _recognizer =
          await _vosk!.createRecognizer(model: _model!, sampleRate: 16000);
      _initialized = true;
    } catch (e) {
      onError?.call(e.toString());
    }
  }

  Future<void> _downloadAndExtract(String basePath) async {
    final zipPath = '$basePath/model.zip';
    await Dio().download(
      'https://alphacephei.com/vosk/models/vosk-model-small-en-us-0.15.zip',
      zipPath,
      onReceiveProgress: (r, t) {
        if (t > 0) _progressCtrl.add(r / t);
      },
    );
    final bytes = await File(zipPath).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    for (final f in archive) {
      if (f.isFile) {
        final file = File('$basePath/${f.name}');
        await file.create(recursive: true);
        await file.writeAsBytes(f.content as List<int>);
      } else {
        await Directory('$basePath/${f.name}').create(recursive: true);
      }
    }
    await File(zipPath).delete();
  }

  @override
  void processChunk(Uint8List pcm16Bytes) async {
    if (!_initialized || _recognizer == null) return;
    try {
      final isEndpoint = await _recognizer!.acceptWaveformBytes(pcm16Bytes);
      final raw = isEndpoint
          ? await _recognizer!.getResult()
          : await _recognizer!.getPartialResult();
      final key = isEndpoint ? '"text"' : '"partial"';
      final match = RegExp('$key\\s*:\\s*"(.*?)"').firstMatch(raw);
      final text = match?.group(1) ?? '';
      if (text.isNotEmpty) {
        onResult?.call(AsrResult(text: text, isEndpoint: isEndpoint));
      }
    } catch (e) {
      onError?.call(e.toString());
    }
  }

  @override
  void resetStream() => _recognizer?.reset();

  @override
  Future<void> dispose() async {
    _initialized = false;
    await _progressCtrl.close();
    await _recognizer?.dispose();
    _recognizer = null;
    _model = null;
  }
}
