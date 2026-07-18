import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../../../Core/services/ai_coordinator_service.dart';

class ObstacleResult {
  final bool detected;
  final String zone; // 'left', 'center', 'right', or ''
  final List<String> labels;
  final List<String> objects;

  const ObstacleResult({
    required this.detected,
    required this.zone,
    required this.labels,
    required this.objects,
  });

  factory ObstacleResult.empty() => const ObstacleResult(
        detected: false,
        zone: '',
        labels: [],
        objects: [],
      );

  @override
  String toString() =>
      'ObstacleResult(detected: $detected, zone: $zone, labels: $labels, objects: $objects)';
}

abstract class VisionDetectionService {
  Future<void> initialize();
  Future<ObstacleResult> processFrame(CameraImage image, int sensorOrientation, DeviceOrientation deviceOrientation);
  bool get isInitialized;
  void dispose();
}

class VisionDetectionServiceImpl implements VisionDetectionService {
  ObjectDetector? _objectDetector;
  ImageLabeler? _imageLabeler;
  bool _initialized = false;
  bool _processingFrame = false;

  @override
  bool get isInitialized => _initialized;

  // Rate limiting timestamp
  int _lastProcessedTime = 0;
  static const int _frameIntervalMs = 120; // Only process every 120ms (approx 8 FPS)

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      debugPrint('[VisionDetection] Initializing ML Kit detectors...');
      
      // Initialize Object Detector for stream mode
      final objectDetectorOptions = ObjectDetectorOptions(
        mode: DetectionMode.stream,
        classifyObjects: true,
        multipleObjects: true,
      );
      _objectDetector = ObjectDetector(options: objectDetectorOptions);

      // Initialize Image Labeler
      final imageLabelerOptions = ImageLabelerOptions(confidenceThreshold: 0.5);
      _imageLabeler = ImageLabeler(options: imageLabelerOptions);

      _initialized = true;
      debugPrint('[VisionDetection] ML Kit Detectors initialized successfully ✅');
    } catch (e) {
      debugPrint('[VisionDetection] Initialization error: $e');
      rethrow;
    }
  }

  @override
  Future<ObstacleResult> processFrame(
    CameraImage image,
    int sensorOrientation,
    DeviceOrientation deviceOrientation,
  ) async {
    // 1. Pre-checks for crash prevention & rate-limiting
    if (!_initialized) return ObstacleResult.empty();

    // Check frame structure validity
    if (image.planes.isEmpty || image.planes.first.bytes.isEmpty) {
      debugPrint('[VisionDetection] Skipped malformed frame: empty planes');
      return ObstacleResult.empty();
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - _lastProcessedTime;

    // Rate-limit gate: skip if too soon
    if (elapsed < _frameIntervalMs) {
      return ObstacleResult.empty();
    }

    // Frame-processing lock: skip if previous inference is still running
    if (_processingFrame) {
      debugPrint('[VisionDetection] Detector is busy, skipping frame');
      return ObstacleResult.empty();
    }

    _processingFrame = true;
    _lastProcessedTime = now;

    try {
      final inputImage = _buildInputImage(image, sensorOrientation, deviceOrientation);
      if (inputImage == null) {
        _processingFrame = false;
        return ObstacleResult.empty();
      }

      // Process Object Detection and Image Labeling in parallel to minimize latency
      final Future<List<DetectedObject>> objectsFuture = _objectDetector!.processImage(inputImage);
      final Future<List<ImageLabel>> labelsFuture = _imageLabeler!.processImage(inputImage);

      final results = await Future.wait([objectsFuture, labelsFuture]);
      final List<DetectedObject> detectedObjects = results[0] as List<DetectedObject>;
      final List<ImageLabel> imageLabels = results[1] as List<ImageLabel>;

      // Analyze findings and determine obstacle zones
      final obstacle = _analyzeDetections(detectedObjects, imageLabels, image.width.toDouble());
      
      _processingFrame = false;

      // Route detection results directly to AiCoordinatorService
      AiCoordinatorService().onVisionDetections(obstacle);

      return obstacle;
    } catch (e) {
      debugPrint('[VisionDetection] Frame processing error: $e');
      _processingFrame = false;
      return ObstacleResult.empty();
    }
  }

  /// Helper to convert CameraImage to InputImage metadata safely without copies
  InputImage? _buildInputImage(
    CameraImage image,
    int sensorOrientation,
    DeviceOrientation deviceOrientation,
  ) {
    try {
      final plane = image.planes.first;

      // Resolve rotation
      InputImageRotation rotation;
      if (Platform.isIOS) {
        final rot = InputImageRotationValue.fromRawValue(sensorOrientation);
        rotation = rot ?? InputImageRotation.rotation0deg;
      } else {
        // Standard Android camera orientation math
        final orientations = {
          DeviceOrientation.portraitUp: 0,
          DeviceOrientation.landscapeLeft: 90,
          DeviceOrientation.portraitDown: 180,
          DeviceOrientation.landscapeRight: 270,
        };
        var rotationCompensation = orientations[deviceOrientation] ?? 0;
        // Standard back camera calculation
        rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
        final rot = InputImageRotationValue.fromRawValue(rotationCompensation);
        rotation = rot ?? InputImageRotation.rotation0deg;
      }

      // Resolve platform-specific format
      final format = InputImageFormatValue.fromRawValue(image.format.raw);

      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format ?? (Platform.isAndroid ? InputImageFormat.nv21 : InputImageFormat.bgra8888),
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    } catch (e) {
      debugPrint('[VisionDetection] InputImage conversion error: $e');
      return null;
    }
  }

  /// Obstacle detection heuristics and zone partitioning
  ObstacleResult _analyzeDetections(
    List<DetectedObject> objects,
    List<ImageLabel> labels,
    double imageWidth,
  ) {
    bool obstacleDetected = false;
    String finalZone = '';
    final List<String> detectedLabels = labels.map((l) => l.label).toList();
    final List<String> objectLabels = [];

    // Analyze each detected object bounding box
    for (final obj in objects) {
      for (final label in obj.labels) {
        objectLabels.add(label.text);
      }

      final box = obj.boundingBox;
      // Calculate normalized horizontal center of bounding box relative to image width
      final centerX = (box.left + box.right) / 2;
      final normalizedX = centerX / imageWidth;

      // Partition the horizontal space into Left, Center, and Right zones
      String zone = '';
      if (normalizedX < 0.3) {
        zone = 'left';
      } else if (normalizedX > 0.7) {
        zone = 'right';
      } else {
        zone = 'center';
      }

      // If an object falls in the 'center' zone (directly in the wheelchair's travel path),
      // classify it as a blocking obstacle.
      if (zone == 'center') {
        obstacleDetected = true;
        finalZone = 'center';
      } else if (finalZone != 'center') {
        // If center is not blocked but left or right is, store it (center takes priority)
        obstacleDetected = true;
        finalZone = zone;
      }
    }

    // Also look at image labels as a fallback for structural blocking (e.g. wall, door)
    if (!obstacleDetected) {
      for (final label in labels) {
        final labelText = label.label.toLowerCase();
        if (labelText.contains('wall') || labelText.contains('door') || labelText.contains('obstacle')) {
          obstacleDetected = true;
          finalZone = 'center'; // Treat major structural blocks as center blocking
          break;
        }
      }
    }

    return ObstacleResult(
      detected: obstacleDetected,
      zone: finalZone,
      labels: detectedLabels,
      objects: objectLabels,
    );
  }

  @override
  void dispose() {
    _objectDetector?.close();
    _imageLabeler?.close();
    _initialized = false;
  }
}
