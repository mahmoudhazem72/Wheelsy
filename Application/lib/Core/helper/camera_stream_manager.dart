import 'dart:developer';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import 'model_helper_files/yolo_detection.dart';

class CameraStreamManager {
  int _frameCounter = 0;
  static const int _frameInterval = 10;

  bool _streaming = false;
  bool _isProcessing = false;

  final void Function(List<YoloDetection> detections, Size imageSize)? onObjectsDetected;

  late final ObjectDetector _objectDetector;
  late final ImageLabeler _imageLabeler;

  CameraStreamManager({this.onObjectsDetected}) {
    _objectDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.stream,
        classifyObjects: true,
        multipleObjects: true,
      ),
    );
    _imageLabeler = ImageLabeler(options: ImageLabelerOptions());
  }

  Future<void> init() async {
    // Native ML Kit models are bundled; no manual file init required.
  }

  Future<void> dispose() async {
    _streaming = false;
    _frameCounter = 0;
    await _objectDetector.close();
    await _imageLabeler.close();
  }

  Future<void> start(CameraController controller) async {
    if (_streaming || (controller.value.isInitialized && controller.value.isStreamingImages)) {
      return;
    }

    try {
      if (!controller.value.isInitialized) {
        await controller.initialize();
      }

      await init();
      _streaming = true;

      await controller.startImageStream((CameraImage image) async {
        if (!_streaming || _isProcessing) return;

        if (++_frameCounter % _frameInterval != 1) return;

        _isProcessing = true;

        try {
          final isAndroidPortrait = defaultTargetPlatform == TargetPlatform.android;
          final Size imageSize = isAndroidPortrait
              ? Size(image.height.toDouble(), image.width.toDouble())
              : Size(image.width.toDouble(), image.height.toDouble());

          final inputImage = _inputImageFromCameraImage(image, controller);
          if (inputImage == null) {
            _isProcessing = false;
            return;
          }

          // Run both ML Kit tasks
          final objectsFuture = _objectDetector.processImage(inputImage);
          final labelsFuture = _imageLabeler.processImage(inputImage);

          final results = await Future.wait([objectsFuture, labelsFuture]);
          final objects = results[0] as List<DetectedObject>;
          final labels = results[1] as List<ImageLabel>;

          List<YoloDetection> parsedDetections = [];

          // Parse objects (bounding boxes for UI)
          for (var obj in objects) {
            String labelText = "Unknown_Obj";
            if (obj.labels.isNotEmpty) {
              labelText = obj.labels.first.text;
            }
            parsedDetections.add(YoloDetection(
              label: "BOX_$labelText", 
              confidence: obj.labels.isNotEmpty ? obj.labels.first.confidence : 1.0,
              boundingBox: obj.boundingBox,
            ));
          }

          // Parse labels (for logic matching A, V, P, S)
          for (var lbl in labels) {
            // Check confidence to filter poor labels
            if (lbl.confidence > 0.4) {
              parsedDetections.add(YoloDetection(
                label: lbl.label,
                confidence: lbl.confidence,
                boundingBox: Rect.zero,
              ));
            }
          }

          onObjectsDetected?.call(parsedDetections, imageSize);
        } catch (e, st) {
          debugPrint('[CameraStreamManager] processing error: $e\n$st');
        } finally {
          _isProcessing = false;
        }
      });
    } catch (e, st) {
      debugPrint('[CameraStreamManager] Start error: $e\n$st');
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

  InputImage? _inputImageFromCameraImage(CameraImage image, CameraController controller) {
    if (controller.value.description == null) return null;

    final camera = controller.value.description;
    final sensorOrientation = camera.sensorOrientation;
    
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[controller.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    
    if (format == null || (Platform.isAndroid && format != InputImageFormat.nv21 && format != InputImageFormat.yuv_420_888)) {
      return null;
    }

    if (image.planes.isEmpty) return null;
    
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  static final Map<DeviceOrientation, int> _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };
}
