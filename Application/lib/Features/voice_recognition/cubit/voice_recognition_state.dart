import 'package:equatable/equatable.dart';

abstract class VoiceRecognitionState extends Equatable {
  const VoiceRecognitionState();

  @override
  List<Object?> get props => [];
}

class VoiceRecognitionInitial extends VoiceRecognitionState {}

class VoiceRecognitionLoading extends VoiceRecognitionState {}

class VoiceRecognitionReady extends VoiceRecognitionState {}

class VoiceRecognitionListening extends VoiceRecognitionState {
  final String partialText;
  final String finalText;

  const VoiceRecognitionListening({
    this.partialText = '',
    this.finalText = '',
  });

  VoiceRecognitionListening copyWith({
    String? partialText,
    String? finalText,
  }) {
    return VoiceRecognitionListening(
      partialText: partialText ?? this.partialText,
      finalText: finalText ?? this.finalText,
    );
  }

  @override
  List<Object?> get props => [partialText, finalText];
}

class VoiceRecognitionError extends VoiceRecognitionState {
  final String message;

  const VoiceRecognitionError(this.message);

  @override
  List<Object?> get props => [message];
}
