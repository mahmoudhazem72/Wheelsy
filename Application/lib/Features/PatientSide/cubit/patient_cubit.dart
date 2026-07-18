import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../Core/helper/camera_stream_manager.dart';
import '../../../Core/services/ble_service.dart';
import 'patient_cubit_state.dart';

class CameraCubit extends Cubit<CameraState> {
  CameraCubit() : super(CameraInitial());

  CameraController? _controller;
  CameraStreamManager? _streamManager;
  bool _setupInProgress = false;

  // ── Initialize camera + ML Kit stream ──────────────────────────
  Future<void> initializeCamera() async {
    if (_setupInProgress) return;
    _setupInProgress = true;

    try {
      emit(CameraLoading());

      // Request permissions
      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();

      if (!cameraStatus.isGranted || !micStatus.isGranted) {
        emit(CameraError('Camera and microphone permissions are required'));
        return;
      }

      // Stop any existing stream first
      await stopStreaming();

      // Small delay to let native side settle after dispose
      await Future.delayed(const Duration(milliseconds: 300));

      // Get available cameras
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        emit(CameraError('No cameras found on this device'));
        return;
      }

      // Prefer back camera for object detection
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.medium,
        // ── CRITICAL: enableAudio must be false ──────────────────
        // Keeping audio enabled locks the hardware microphone on
        // Android, which prevents the Vosk/STT voice engine from
        // capturing audio simultaneously. Setting it false releases
        // the mic so both camera and voice streams can run together.
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      try {
        await controller.initialize();
      } catch (e) {
        debugPrint('[CameraCubit] Camera initialize failed: $e');
        await controller.dispose();
        emit(CameraError('Failed to initialize camera: $e'));
        return;
      }

      if (isClosed) {
        await controller.dispose();
        return;
      }

      // Set up ML Kit stream manager
      final streamManager = CameraStreamManager(
        onObjectsDetected: (detections, imageSize) {
          if (isClosed) return;

          debugPrint(
              '==== ML Kit raw detections count: ${detections.length} ====');

          if (detections.isNotEmpty) {
            final categories = detections.map((e) {
              debugPrint('ML Kit detected raw label: "${e.label}"');
              return _getCategoryForClass(e.label);
            }).toSet();
            final categoryString = categories.join(',');
            debugPrint('ML Kit sending to ESP: "$categoryString"');
            BleService().sendPayload(categoryString.codeUnits);
          }

          final currentState = state;
          if (currentState is CameraReady) {
            emit(currentState.copyWith(
              detections: detections,
              imageSize: imageSize,
            ));
          }
        },
      );

      await streamManager.start(controller);

      if (isClosed) {
        await streamManager.dispose();
        await controller.dispose();
        return;
      }

      _controller = controller;
      _streamManager = streamManager;

      emit(CameraReady(
        controller: controller,
        isLive: true,
        isMicOn: true,
        isCameraOn: true,
        detections: const [],
        imageSize: Size.zero,
      ));
    } catch (e) {
      debugPrint('[CameraCubit] initializeCamera error: $e');
      emit(CameraError('Failed to initialize camera: $e'));
    } finally {
      _setupInProgress = false;
    }
  }

  // ── Stop the image stream (does NOT dispose the controller) ────
  Future<void> stopStreaming() async {
    final controller = _controller;
    final streamManager = _streamManager;

    _controller = null;
    _streamManager = null;

    try {
      if (controller != null && controller.value.isInitialized) {
        await streamManager?.stop(controller);
      }
    } catch (e) {
      debugPrint('[CameraCubit] Stop stream error: $e');
    }

    try {
      await streamManager?.dispose();
    } catch (e) {
      debugPrint('[CameraCubit] StreamManager dispose error: $e');
    }

    try {
      await controller?.dispose();
    } catch (e) {
      debugPrint('[CameraCubit] Controller dispose error: $e');
    }
  }

  // ── Toggle mic (state only — ASR widget handles its own stream) ─
  void toggleMic() {
    final currentState = state;
    if (currentState is CameraReady) {
      emit(currentState.copyWith(isMicOn: !currentState.isMicOn));
    }
  }

  // ── Toggle camera on/off ────────────────────────────────────────
  // When the user turns the camera OFF we pause the ML Kit image
  // stream so we stop burning CPU/GPU and stop sending obstacle
  // payloads to the ESP32. We keep the CameraController alive so
  // the camera hardware is not fully released (fast resume).
  //
  // When the user turns it back ON we resume the image stream.
  Future<void> toggleCamera() async {
    final currentState = state;
    if (currentState is! CameraReady) return;

    final controller = _controller;
    final streamManager = _streamManager;

    if (controller == null || streamManager == null) return;
    if (!controller.value.isInitialized) return;

    if (currentState.isCameraOn) {
      // ── Turning OFF ────────────────────────────────────────────
      // Pause the frame stream — isStreamingImages guard is inside stop()
      await streamManager.stop(controller);
      emit(currentState.copyWith(
        isCameraOn: false,
        detections: const [],          // clear stale overlays
        imageSize: Size.zero,
      ));
    } else {
      // ── Turning ON ─────────────────────────────────────────────
      // Resume frame stream — isStreamingImages guard is inside start()
      await streamManager.start(controller);
      emit(currentState.copyWith(isCameraOn: true));
    }
  }

  void updateLiveStatus(bool isLive) {
    final currentState = state;
    if (currentState is CameraReady) {
      emit(currentState.copyWith(isLive: isLive));
    }
  }

  @override
  Future<void> close() async {
    await stopStreaming();
    return super.close();
  }

  // ── Object-class → ESP32 category mapper ───────────────────────
  String _getCategoryForClass(String rawLabel) {
    // Strip the BOX_ prefix that object-detection labels carry
    String label = rawLabel.startsWith('BOX_')
        ? rawLabel.replaceFirst('BOX_', '')
        : rawLabel;

    if (label.contains(':')) {
      label = label.split(':').last.trim();
    } else {
      label = label.trim();
    }

    const animals = {
      'bird', 'cat', 'dog', 'horse', 'sheep', 'cow',
      'elephant', 'bear', 'zebra', 'giraffe'
    };
    const vehicles = {
      'bicycle', 'car', 'motorcycle', 'airplane',
      'bus', 'train', 'truck', 'boat'
    };
    const street = {
      'traffic light', 'fire hydrant', 'stop sign',
      'parking meter', 'bench'
    };
    const person = {'person'};

    if (animals.contains(label)) return 'A';
    if (vehicles.contains(label)) return 'V';
    if (person.contains(label)) return 'P';
    if (street.contains(label)) return 'S';

    return 'O'; // Other objects
  }
}