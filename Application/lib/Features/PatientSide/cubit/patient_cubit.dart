// camera_cubit.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wheelsy_version1_app/Core/helper/camera_stream_manager.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_cubit_state.dart';
import 'package:wheelsy_version1_app/Core/services/ble_service.dart';

class CameraCubit extends Cubit<CameraState> {
  CameraCubit() : super(CameraInitial());

  CameraController? _controller;
  CameraStreamManager? _streamManager;
  bool _setupInProgress = false;

  Future<void> initializeCamera() async {
    if (_setupInProgress) return;
    _setupInProgress = true;

    try {
      emit(CameraLoading());

      //? Request permissions
      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();

      if (!cameraStatus.isGranted || !micStatus.isGranted) {
        emit(CameraError('Camera and microphone permissions are required'));
        return;
      }

      //? Stop any existing stream first
      await stopStreaming();

      // Small delay to let native side settle after dispose
      await Future.delayed(const Duration(milliseconds: 300));

      //? Get available cameras
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        emit(CameraError('No cameras found on this device'));
        return;
      }

      //? Prefer back camera for object detection
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.yuv420,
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

      //? Set up YOLO stream manager
      final streamManager = CameraStreamManager(
        onObjectsDetected: (detections, imageSize) {
          if (isClosed) return;

          debugPrint('==== YOLO raw detections count: ${detections.length} ====');

          if (detections.isNotEmpty) {
            final categories = detections.map((e) {
               debugPrint('YOLO detected raw label: "${e.label}"');
               return _getCategoryForClass(e.label);
            }).toSet();
            final categoryString = categories.join(',');
            debugPrint('YOLO sending to ESP: "$categoryString"');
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

  void toggleMic() {
    final currentState = state;
    if (currentState is CameraReady) {
      emit(currentState.copyWith(isMicOn: !currentState.isMicOn));
    }
  }

  void toggleCamera() {
    final currentState = state;
    if (currentState is CameraReady) {
      emit(currentState.copyWith(isCameraOn: !currentState.isCameraOn));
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

  String _getCategoryForClass(String rawLabel) {
    String label = rawLabel;
    if (rawLabel.contains(':')) {
      label = rawLabel.split(':').last.trim();
    } else {
      label = rawLabel.trim();
    }
  
    const animals = {'bird', 'cat', 'dog', 'horse', 'sheep', 'cow', 'elephant', 'bear', 'zebra', 'giraffe'};
    const vehicles = {'bicycle', 'car', 'motorcycle', 'airplane', 'bus', 'train', 'truck', 'boat'};
    const street = {'traffic light', 'fire hydrant', 'stop sign', 'parking meter', 'bench'};
    const person = {'person'};
    
    if (animals.contains(label)) return 'A';
    if (vehicles.contains(label)) return 'V';
    if (person.contains(label)) return 'P';
    if (street.contains(label)) return 'S';
    
    return 'O'; // Other Objects
  }
}