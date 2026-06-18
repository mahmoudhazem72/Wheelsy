import 'dart:developer';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import 'package:wheelsy_version1_app/Core/helper/model_helper_files/test_model.dart';
import 'package:wheelsy_version1_app/Core/helper/model_helper_files/yolo_detection.dart';

class CameraStreamManager {
  int _frameCounter = 0;
  static const int _frameInterval = 10;

  bool _streaming = false;
  final yoloManager = YoloModelManager();

  final void Function(List<YoloDetection> detections, Size imageSize)?
  onObjectsDetected;

  CameraStreamManager({this.onObjectsDetected});

  Future<void> init() async {
    final tempDir = Directory.systemTemp;

    final modelFile = File('${tempDir.path}/yolo11n_float16.tflite');
    if (!await modelFile.exists()) {
      final byteData = await rootBundle.load('assets/ai_model/yolo11n_float16.tflite');
      await modelFile.writeAsBytes(byteData.buffer.asUint8List());
    }

    final labelsFile = File('${tempDir.path}/classes.txt');
    if (!await labelsFile.exists()) {
      final byteData = await rootBundle.load('assets/ai_model/classes.txt');
      await labelsFile.writeAsBytes(byteData.buffer.asUint8List());
    }

    await yoloManager.initialize(modelFile: modelFile, labelsFile: labelsFile);
  }

  Future<void> dispose() async {
    _streaming = false;
    _frameCounter = 0;
    await yoloManager.dispose();
  }

  Future<void> start(CameraController controller) async {
    if (_streaming ||
        (controller.value.isInitialized &&
            controller.value.isStreamingImages)) {
      log('check detection: already streaming-------------');
      return;
    }

    try {
      if (!controller.value.isInitialized) {
        log('check detection: not initialized-------------');
        await controller.initialize();
      }

      await init();
      _streaming = true;

      await controller.startImageStream((CameraImage image) async {
        log('check detection:  start stream -------------');
        if (!_streaming) return;

        if (++_frameCounter % _frameInterval != 1) return;

        if (!yoloManager.isReady) {
          log('check detection: YOLO is busy, skipping frame');
          return;
        }

        final bool frontCamera =
            controller.value.description.lensDirection ==
            CameraLensDirection.front;
        log('check detection:  start process ------ccccc-------');

        final isAndroidPortrait =
            defaultTargetPlatform == TargetPlatform.android;
        final Size imageSize = isAndroidPortrait
            ? Size(image.height.toDouble(), image.width.toDouble())
            : Size(image.width.toDouble(), image.height.toDouble());

        final detections = await yoloManager.detectFromCameraStream(
          image,
          frontCamera: frontCamera,
          imageWasTakenAsLandscape: false,
          landscapeToRight: false,
          confidenceThreshold: 0.25,
        );
        log(
          'check detection:  process detections $detections ------ RESULT-------',
        );
        onObjectsDetected?.call(detections, imageSize);
      });
    } catch (e, st) {
      debugPrint('[CameraStreamManager] Start error: $e\\n$st');
      _streaming = false;
    }
  }

  Future<void> stop(CameraController controller) async {
    _streaming = false;
    if (!controller.value.isInitialized) return;

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (e) {
      debugPrint('[CameraStreamManager] Stop stream error: $e');
    }
  }
}
