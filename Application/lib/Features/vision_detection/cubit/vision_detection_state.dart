import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';
import '../data/vision_detection_service.dart';

abstract class VisionDetectionState extends Equatable {
  const VisionDetectionState();

  @override
  List<Object?> get props => [];
}

class VisionDetectionInitial extends VisionDetectionState {}

class VisionDetectionLoading extends VisionDetectionState {}

class VisionDetectionReady extends VisionDetectionState {
  final CameraController controller;

  const VisionDetectionReady(this.controller);

  @override
  List<Object?> get props => [controller];
}

class VisionDetectionActive extends VisionDetectionState {
  final CameraController controller;
  final ObstacleResult obstacleResult;
  final bool isCameraOn;
  final bool isLive;

  const VisionDetectionActive({
    required this.controller,
    required this.obstacleResult,
    this.isCameraOn = true,
    this.isLive = true,
  });

  VisionDetectionActive copyWith({
    CameraController? controller,
    ObstacleResult? obstacleResult,
    bool? isCameraOn,
    bool? isLive,
  }) {
    return VisionDetectionActive(
      controller: controller ?? this.controller,
      obstacleResult: obstacleResult ?? this.obstacleResult,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      isLive: isLive ?? this.isLive,
    );
  }

  @override
  List<Object?> get props => [controller, obstacleResult, isCameraOn, isLive];
}

class VisionDetectionError extends VisionDetectionState {
  final String message;

  const VisionDetectionError(this.message);

  @override
  List<Object?> get props => [message];
}
