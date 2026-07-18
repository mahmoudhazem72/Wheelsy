import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/voice_recognition_service.dart';
import 'voice_recognition_state.dart';

class VoiceRecognitionCubit extends Cubit<VoiceRecognitionState> {
  final VoiceRecognitionService _service;
  StreamSubscription? _partialSub;
  StreamSubscription? _finalSub;

  VoiceRecognitionCubit(this._service) : super(VoiceRecognitionInitial());

  Future<void> initEngine() async {
    if (_service.isInitialized) {
      emit(VoiceRecognitionReady());
      return;
    }

    emit(VoiceRecognitionLoading());
    try {
      await _service.initialize();
      emit(VoiceRecognitionReady());
    } catch (e) {
      emit(VoiceRecognitionError('Failed to initialize speech engine: $e'));
    }
  }

  Future<void> toggleListening(bool start) async {
    if (start) {
      if (!_service.isInitialized) {
        await initEngine();
      }
      
      if (state is! VoiceRecognitionReady && state is! VoiceRecognitionListening) return;

      try {
        _partialSub?.cancel();
        _finalSub?.cancel();

        emit(const VoiceRecognitionListening());

        _partialSub = _service.partialResultsStream.listen((partial) {
          final currentState = state;
          if (currentState is VoiceRecognitionListening) {
            emit(currentState.copyWith(partialText: partial));
          }
        });

        _finalSub = _service.finalResultsStream.listen((finalText) {
          final currentState = state;
          if (currentState is VoiceRecognitionListening) {
            emit(currentState.copyWith(
              finalText: finalText,
              partialText: '', // Clear partial text upon receiving final
            ));
          }
        });

        await _service.startListening();
      } catch (e) {
        emit(VoiceRecognitionError('Failed to start speech service: $e'));
      }
    } else {
      try {
        await _service.stopListening();
        _partialSub?.cancel();
        _finalSub?.cancel();
        emit(VoiceRecognitionReady());
      } catch (e) {
        emit(VoiceRecognitionError('Failed to stop speech service: $e'));
      }
    }
  }

  @override
  Future<void> close() async {
    _partialSub?.cancel();
    _finalSub?.cancel();
    return super.close();
  }
}
