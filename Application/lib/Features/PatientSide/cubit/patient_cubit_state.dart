import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'package:wheelsy_version1_app/Core/helper/model_helper_files/yolo_detection.dart';

abstract class CameraState {}

class CameraInitial extends CameraState {}

class CameraLoading extends CameraState {}

class CameraReady extends CameraState {
  final CameraController controller;
  final bool isLive;
  final bool isMicOn;
  final bool isCameraOn;
  final List<YoloDetection> detections;
  final Size imageSize;

  CameraReady({
    required this.controller,
    required this.isLive,
    required this.isMicOn,
    required this.isCameraOn,
    this.detections = const [],
    this.imageSize = Size.zero,
  });
}

class CameraError extends CameraState {
  final String message;
  CameraError(this.message);
}

extension CameraReadyCopyWith on CameraReady {
  CameraReady copyWith({
    CameraController? controller,
    bool? isLive,
    bool? isMicOn,
    bool? isCameraOn,
    List<YoloDetection>? detections,
    Size? imageSize,
  }) {
    return CameraReady(
      controller: controller ?? this.controller,
      isLive: isLive ?? this.isLive,
      isMicOn: isMicOn ?? this.isMicOn,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      detections: detections ?? this.detections,
      imageSize: imageSize ?? this.imageSize,
    );
  }
}