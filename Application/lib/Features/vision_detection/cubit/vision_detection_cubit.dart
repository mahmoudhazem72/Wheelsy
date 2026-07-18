import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../Core/services/ws_client_service.dart';
import '../data/vision_detection_service.dart';
import 'vision_detection_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
// VisionDetectionCubit
// Owns the CameraController lifecycle and drives ML Kit frame processing.
// Only ONE image stream is ever active at a time.
// ─────────────────────────────────────────────────────────────────────────────
class VisionDetectionCubit extends Cubit<VisionDetectionState> {
  final VisionDetectionService _visionService;

  VisionDetectionCubit(this._visionService) : super(VisionDetectionInitial());

  CameraController? _controller;
  CameraDescription? _cameraDescription;
  bool _setupInProgress = false;
  bool _streamActive = false;

  // ── Camera init ────────────────────────────────────────────────────────────
  Future<void> initializeCamera() async {
    if (_setupInProgress) return;
    _setupInProgress = true;

    try {
      emit(VisionDetectionLoading());

      // Request camera permission
      final cameraStatus = await Permission.camera.request();
      if (!cameraStatus.isGranted) {
        emit(const VisionDetectionError('Camera permission denied'));
        return;
      }

      // Stop any existing stream first
      await _stopStream();
      await Future.delayed(const Duration(milliseconds: 200));

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        emit(const VisionDetectionError('No cameras found'));
        return;
      }

      _cameraDescription = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        _cameraDescription!,
        ResolutionPreset.medium,
        enableAudio: false,
        // Use nv21 on Android (required by ML Kit), bgra8888 on iOS
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      try {
        await controller.initialize();
      } catch (e) {
        debugPrint('[VisionCubit] Camera init failed: $e');
        await controller.dispose();
        emit(VisionDetectionError('Failed to initialize camera: $e'));
        return;
      }

      if (isClosed) {
        await controller.dispose();
        return;
      }

      // Initialize ML Kit detectors once
      if (!_visionService.isInitialized) {
        await _visionService.initialize();
      }

      _controller = controller;
      _startImageStream(controller);

      if (!isClosed) {
        emit(VisionDetectionActive(
          controller: controller,
          obstacleResult: ObstacleResult.empty(),
        ));
      }
    } catch (e) {
      debugPrint('[VisionCubit] initializeCamera error: $e');
      emit(VisionDetectionError('Camera error: $e'));
    } finally {
      _setupInProgress = false;
    }
  }

  // ── Start image stream ─────────────────────────────────────────────────────
  void _startImageStream(CameraController controller) {
    if (_streamActive || !controller.value.isInitialized) return;
    _streamActive = true;

    controller.startImageStream((CameraImage image) async {
      if (!_streamActive || isClosed) return;
      if (image.planes.isEmpty || image.planes.first.bytes.isEmpty) return;

      final sensorOrientation = _cameraDescription?.sensorOrientation ?? 0;
      final deviceOrientation =
          controller.value.deviceOrientation;

      final result = await _visionService.processFrame(
        image,
        sensorOrientation,
        deviceOrientation,
      );

      // Only emit state when an obstacle is detected to minimise rebuilds
      if (result.detected) {
        WsClientService().logVisionResult(
          obstacleDetected: result.detected,
          zone: result.zone,
        );
      }

      final currentState = state;
      if (currentState is VisionDetectionActive && !isClosed) {
        emit(currentState.copyWith(obstacleResult: result));
      }
    });
  }

  // ── Stop stream only ───────────────────────────────────────────────────────
  Future<void> _stopStream() async {
    _streamActive = false;
    try {
      if (_controller != null && _controller!.value.isInitialized) {
        if (_controller!.value.isStreamingImages) {
          await _controller!.stopImageStream();
        }
      }
    } catch (e) {
      debugPrint('[VisionCubit] stopImageStream error: $e');
    }
  }

  // ── Pause camera (called on app paused lifecycle) ──────────────────────────
  Future<void> pauseCamera() async {
    await _stopStream();
  }

  // ── Resume camera (called on app resumed lifecycle, only if paused) ────────
  Future<void> resumeCamera() async {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      _startImageStream(controller);
    } else {
      await initializeCamera();
    }
  }

  // ── Toggle camera display state ───────────────────────────────────────────
  void toggleCamera() {
    final currentState = state;
    if (currentState is VisionDetectionActive) {
      emit(currentState.copyWith(isCameraOn: !currentState.isCameraOn));
    }
  }

  // ── Full dispose ───────────────────────────────────────────────────────────
  Future<void> _fullDispose() async {
    _streamActive = false;
    final controller = _controller;
    _controller = null;

    try {
      if (controller != null && controller.value.isInitialized) {
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
      }
    } catch (e) {
      debugPrint('[VisionCubit] stopStream on dispose error: $e');
    }

    try {
      await controller?.dispose();
    } catch (e) {
      debugPrint('[VisionCubit] controller dispose error: $e');
    }
  }

  @override
  Future<void> close() async {
    await _fullDispose();
    return super.close();
  }
}
