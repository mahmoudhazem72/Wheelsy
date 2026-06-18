import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

class AsrResult {
  final String text;
  final bool isEndpoint;
  const AsrResult({required this.text, required this.isEndpoint});
}

class AsrService {
  bool _initialized = false;
  SendPort? _sendPort;
  ReceivePort? _receivePort;
  StreamSubscription? _subscription;

  bool get isInitialized => _initialized;

  // Internal callbacks
  Function(AsrResult result)? onResult;
  Function(String error)? onError;

  Future<void> initialize() async {
    final dir = await getTemporaryDirectory();


    final encoder = await _extract('assets/ai_model/speech_model/encoder-epoch-99-avg-1.onnx', dir);
    final decoder = await _extract('assets/ai_model/speech_model/decoder-epoch-99-avg-1.onnx', dir);
    final joiner  = await _extract('assets/ai_model/speech_model/joiner-epoch-99-avg-1.onnx', dir);
    final tokens  = await _extract('assets/ai_model/speech_model/tokens.txt', dir);

    _receivePort = ReceivePort();
    await Isolate.spawn(_asrIsolateEntry, {
      'sendPort': _receivePort!.sendPort,
      'encoder': encoder,
      'decoder': decoder,
      'joiner': joiner,
      'tokens': tokens,
      'rootToken': RootIsolateToken.instance,
    });

    final completer = Completer<void>();
    _subscription = _receivePort!.listen((message) {
      if (message is SendPort) {
        _sendPort = message;
        _initialized = true;
        completer.complete();
        print('✅ ASR Isolate ready');
      } else if (message is Map) {
        if (message['type'] == 'result') {
          onResult?.call(AsrResult(
            text: message['text'],
            isEndpoint: message['isEndpoint'],
          ));
        } else if (message['type'] == 'error') {
          onError?.call(message['message']);
        }
      }
    });

    await completer.future;
  }

  // Expects raw PCM bytes directly from platform channel listener
  void processChunk(Uint8List pcm16Bytes) {
    if (!_initialized || _sendPort == null) return;
    _sendPort!.send({'type': 'chunk', 'data': pcm16Bytes});
  }

  void resetStream() {
    _sendPort?.send({'type': 'reset'});
  }

  void dispose() {
    _sendPort?.send({'type': 'dispose'});
    _subscription?.cancel();
    _receivePort?.close();
    _initialized = false;
  }

  Future<String> _extract(String asset, Directory dir) async {
    final name = asset.split('/').last;
    final file = File('${dir.path}/$name');
    if (!file.existsSync()) {
      final data = await rootBundle.load(asset);
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    }
    return file.path;
  }
}

// ── Background Isolate ──────────────────────────────────────────────────

void _asrIsolateEntry(Map<String, dynamic> args) async {
  final SendPort mainSendPort = args['sendPort'];
  final rootToken = args['rootToken'] as RootIsolateToken?;
  if (rootToken != null) BackgroundIsolateBinaryMessenger.ensureInitialized(rootToken);

  sherpa_onnx.initBindings();

  final config = sherpa_onnx.OnlineRecognizerConfig(
    model: sherpa_onnx.OnlineModelConfig(
      transducer: sherpa_onnx.OnlineTransducerModelConfig(
        encoder: args['encoder'],
        decoder: args['decoder'],
        joiner: args['joiner'],
      ),
      tokens: args['tokens'],
      numThreads: 2,
      debug: false,
      modelType: 'zipformer',
    ),
    decodingMethod: 'greedy_search',
    maxActivePaths: 4,
    enableEndpoint: true,
    rule1MinTrailingSilence: 0.8,
    rule2MinTrailingSilence: 0.4,
    rule3MinUtteranceLength: 300,
  );

  sherpa_onnx.OnlineRecognizer? recognizer;
  sherpa_onnx.OnlineStream? stream;

  try {
    recognizer = sherpa_onnx.OnlineRecognizer(config);
    stream = recognizer.createStream();
  } catch (e) {
    mainSendPort.send({'type': 'error', 'message': e.toString()});
    return;
  }

  final isolateReceivePort = ReceivePort();
  mainSendPort.send(isolateReceivePort.sendPort); // handshake

  isolateReceivePort.listen((message) {
    if (message is! Map) return;

    if (message['type'] == 'chunk') {
      final Uint8List bytes = message['data'];
      // Convert PCM 16-bit safely. Clone for proper byte alignment
      final alignedBytes = Uint8List.fromList(bytes);
      final int16 = alignedBytes.buffer.asInt16List();
      final f32 = Float32List(int16.length);
      for (var i = 0; i < int16.length; i++) {
        f32[i] = int16[i] / 32768.0;
      }

      stream!.acceptWaveform(sampleRate: 16000, samples: f32);

      while (recognizer!.isReady(stream!)) {
        recognizer.decode(stream!);
      }

      final text = recognizer.getResult(stream!).text;
      final isEndpoint = recognizer.isEndpoint(stream!);

      if (isEndpoint) recognizer.reset(stream!);

      mainSendPort.send({
        'type': 'result',
        'text': text,
        'isEndpoint': isEndpoint,
      });

    } else if (message['type'] == 'reset') {
      stream?.free();
      stream = recognizer!.createStream();

    } else if (message['type'] == 'dispose') {
      stream?.free();
      recognizer?.free();
      isolateReceivePort.close();
    }
  });
}
