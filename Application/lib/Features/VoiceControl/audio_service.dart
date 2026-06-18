import 'dart:async';
import 'dart:typed_data';
import 'package:record/record.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _subscription;
  bool _isListening = false;

  bool get isListening => _isListening;

  Future<void> startListening(void Function(Uint8List chunk) onChunk) async {
    if (await _recorder.hasPermission()) {
      _isListening = true;
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      _subscription = stream.listen(
        (data) {
          onChunk(data);
        },
        onDone: () {
          _isListening = false;
        },
        onError: (_) {
          _isListening = false;
        },
      );
    }
  }

  Future<void> stopListening() async {
    await _subscription?.cancel();
    _subscription = null;
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    _isListening = false;
  }

  void dispose() {
    _subscription?.cancel();
    _recorder.dispose();
  }
}
