import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import 'model_helper_files/yolo_detection.dart';

class CameraStreamManager {
  // ── Frame throttling ───────────────────────────────────────────
  // Process only 1 out of every _frameInterval frames to prevent
  // CPU/GPU overload and give the ML Kit pipeline room to breathe.
  int _frameCounter = 0;
  static const int _frameInterval = 10;

  // ── Processing lock ────────────────────────────────────────────
  // A strict re-entrancy guard so that if ML Kit is still working
  // on the previous frame, we simply skip the incoming one instead
  // of queuing up work that causes memory bloat and crashes.
  bool _isProcessing = false;

  // ── Stream state ───────────────────────────────────────────────
  bool _streaming = false;

  // ── Callback ───────────────────────────────────────────────────
  final void Function(List<YoloDetection> detections, Size imageSize)?
      onObjectsDetected;

  // ── ML Kit detectors ───────────────────────────────────────────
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

  // ── Start streaming ────────────────────────────────────────────
  Future<void> start(CameraController controller) async {
    // Guard: already streaming or stream already active on controller
    if (_streaming) return;
    if (!controller.value.isInitialized) return;

    // isStreamingImages guard — avoid double-starting the native stream
    if (controller.value.isStreamingImages) {
      debugPrint('[CameraStreamManager] Stream already active, skipping start.');
      _streaming = true;
      return;
    }

    try {
      _streaming = true;
      _frameCounter = 0;

      await controller.startImageStream((CameraImage image) async {
        // ── Frame throttling ────────────────────────────────────
        _frameCounter++;
        if (_frameCounter % _frameInterval != 1) return;

        // ── Processing lock ─────────────────────────────────────
        if (!_streaming || _isProcessing) return;
        _isProcessing = true;

        try {
          final bool isAndroidPortrait =
              defaultTargetPlatform == TargetPlatform.android;
          final Size imageSize = isAndroidPortrait
              ? Size(image.height.toDouble(), image.width.toDouble())
              : Size(image.width.toDouble(), image.height.toDouble());

          final inputImage = _inputImageFromCameraImage(image, controller);
          if (inputImage == null) return;

          List<DetectedObject> objects = [];
          List<ImageLabel> labels = [];

          try {
            objects = await _objectDetector.processImage(inputImage);
          } catch (e, st) {
            debugPrint("ObjectDetector failed: $e\n$st");
          }

          try {
            labels = await _imageLabeler.processImage(inputImage);
          } catch (e, st) {
            debugPrint("ImageLabeler failed: $e\n$st");
          }

          final List<YoloDetection> parsedDetections = [];

          // Objects → bounding boxes for UI overlay
          for (final obj in objects) {
            final labelText =
                obj.labels.isNotEmpty ? obj.labels.first.text : 'Unknown_Obj';
            parsedDetections.add(YoloDetection(
              label: 'BOX_$labelText',
              confidence:
                  obj.labels.isNotEmpty ? obj.labels.first.confidence : 1.0,
              boundingBox: obj.boundingBox,
            ));
          }

          // Labels → semantic scene understanding (A, V, P, S logic)
          for (final lbl in labels) {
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
          debugPrint('[CameraStreamManager] Processing error: $e\n$st');
        } finally {
          // ── Always release the processing lock ─────────────────
          _isProcessing = false;
        }
      });
    } catch (e, st) {
      debugPrint('[CameraStreamManager] Start error: $e\n$st');
      _streaming = false;
    }
  }

  // ── Stop streaming ─────────────────────────────────────────────
  Future<void> stop(CameraController controller) async {
    _streaming = false;
    _isProcessing = false;
    _frameCounter = 0;

    if (!controller.value.isInitialized) return;

    // isStreamingImages guard — avoid stopping a stream that isn't running
    if (!controller.value.isStreamingImages) {
      debugPrint('[CameraStreamManager] Stream already stopped, skipping stop.');
      return;
    }

    try {
      await controller.stopImageStream();
    } catch (e) {
      debugPrint('[CameraStreamManager] Stop stream error: $e');
    }
  }

  // ── Dispose ML Kit resources ───────────────────────────────────
  Future<void> dispose() async {
    _streaming = false;
    _isProcessing = false;
    _frameCounter = 0;
    await _objectDetector.close();
    await _imageLabeler.close();
  }

  // ── YUV420 to NV21 Converter (Task 5) ──────────────────────────
  Uint8List _convertYUV420ToNV21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final yBuffer = yPlane.bytes;
    final uBuffer = uPlane.bytes;
    final vBuffer = vPlane.bytes;

    final numPixels = width * height;
    final nv21 = Uint8List(numPixels + (numPixels ~/ 2));

    // 1. Copy Y plane (luminance) handling row stride padding
    int idY = 0;
    for (int y = 0; y < height; y++) {
      final int yOffset = y * yPlane.bytesPerRow;
      for (int x = 0; x < width; x++) {
        nv21[idY++] = yBuffer[yOffset + x];
      }
    }

    // 2. Interleave U and V planes (NV21 expects V-U-V-U...)
    final int uvWidth = width ~/ 2;
    final int uvHeight = height ~/ 2;
    int idUV = numPixels;

    for (int y = 0; y < uvHeight; y++) {
      final int uOffset = y * uPlane.bytesPerRow;
      final int vOffset = y * vPlane.bytesPerRow;

      for (int x = 0; x < uvWidth; x++) {
        final int uPixelIdx = uOffset + x * (uPlane.bytesPerPixel ?? 1);
        final int vPixelIdx = vOffset + x * (vPlane.bytesPerPixel ?? 1);

        nv21[idUV++] = vBuffer[vPixelIdx];
        nv21[idUV++] = uBuffer[uPixelIdx];
      }
    }

    return nv21;
  }

  // ── InputImage builder ─────────────────────────────────────────
  InputImage? _inputImageFromCameraImage(
      CameraImage image, CameraController controller) {
    final camera = controller.value.description;
    final sensorOrientation = camera.sensorOrientation;

    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation =
          _orientations[controller.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation =
            (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null ||
        (Platform.isAndroid &&
            format != InputImageFormat.nv21 &&
            format != InputImageFormat.yuv_420_888)) {
      return null;
    }

    if (image.planes.isEmpty) return null;

    // ── Detailed Logging (Task 1) ────────────────────────────────
    debugPrint("===== CAMERA FRAME =====");
    debugPrint("Width: ${image.width}");
    debugPrint("Height: ${image.height}");
    debugPrint("Raw format: ${image.format.raw}");

    final detectedFormat =
        InputImageFormatValue.fromRawValue(image.format.raw);

    debugPrint("MLKit format: $detectedFormat");
    debugPrint("Planes: ${image.planes.length}");

    for (int i = 0; i < image.planes.length; i++) {
      final plane = image.planes[i];

      debugPrint(
        "Plane $i -> "
        "bytes=${plane.bytes.length}, "
        "bytesPerRow=${plane.bytesPerRow}"
      );
    }

    // ── NV21 Frame Conversion / Extraction (Task 4 & 5) ─────────────
    Uint8List bytes;
    InputImageFormat finalFormat = format;
    int bytesPerRow = image.planes[0].bytesPerRow;

    if (Platform.isAndroid) {
      if (image.planes.length == 3) {
        // Multi-plane YUV_420_888 -> convert to single-plane NV21
        bytes = _convertYUV420ToNV21(image);
        finalFormat = InputImageFormat.nv21;
        // Since the converted NV21 buffer has no row stride/padding, bytesPerRow is width
        bytesPerRow = image.width;
      } else {
        // Single-plane NV21 (or format already NV21)
        bytes = image.planes.first.bytes;
        finalFormat = InputImageFormat.nv21;
        bytesPerRow = image.planes.first.bytesPerRow;
      }
    } else {
      // iOS BGRA8888 or other formats
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      bytes = allBytes.done().buffer.asUint8List();
    }

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: finalFormat,
        bytesPerRow: bytesPerRow,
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
