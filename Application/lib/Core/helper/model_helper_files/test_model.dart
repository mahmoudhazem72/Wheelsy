import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:image/image.dart' as img;
import 'package:wheelsy_version1_app/Core/helper/model_helper_files/yolo_detection.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

// class YoloDetection {
//   final String label;
//   final double confidence;
//   final Rect boundingBox; // values in [0,1] relative to image size

//   const YoloDetection({
//     required this.label,
//     required this.confidence,
//     required this.boundingBox,
//   });

//   @override
//   String toString() =>
//       'YoloDetection(label: $label, confidence: ${confidence.toStringAsFixed(2)}, box: $boundingBox)';
// }

// ---------------------------------------------------------------------------
// Manager
// ---------------------------------------------------------------------------

class YoloModelManager {
  // ── state flags ────────────────────────────────────────────────────────────
  bool _modelInit = false;
  bool _isProcessing = false;
  bool _isDisposed = false;
  bool modelMissing = false;

  // ── TFLite handles ─────────────────────────────────────────────────────────
  Interpreter? _interpreter;
  IsolateInterpreter? _isolated;

  // ── labels ─────────────────────────────────────────────────────────────────
  List<String> _labels = [];

  // ── dynamically resolved tensor metadata ──────────────────────────────────
  late int _inputBatch, _inputH, _inputW, _inputC;

  /// True when the model is ready to run inference.
  bool get isReady => _modelInit && !_isProcessing && !_isDisposed;

  String get modelInfo {
    if (!_modelInit) return 'Not initialized';
    return 'Input: ${_inputBatch}×${_inputH}×${_inputW}×$_inputC  '
        'Labels: ${_labels.length}';
  }

  // ── lifecycle ──────────────────────────────────────────────────────────────

  /// Initialize the model from [modelFile] and [labelsFile].
  ///
  /// Both files must already exist on-disk (caller is responsible for
  /// bundling / downloading them).
  Future<void> initialize({
    required File modelFile,
    required File labelsFile,
  }) async {
    if (_isDisposed) throw StateError('YoloModelManager has been disposed');
    if (_modelInit || _isProcessing) {
      log('YOLO: already initialized or busy – skipping');
      return;
    }

    if (!await modelFile.exists()) {
      log('YOLO: model file not found at ${modelFile.path}');
      modelMissing = true;
      return;
    }
    if (!await labelsFile.exists()) {
      log('YOLO: labels file not found at ${labelsFile.path}');
      modelMissing = true;
      return;
    }

    _isProcessing = true;

    try {
      // ── interpreter ────────────────────────────────────────────────────────
      final options = InterpreterOptions()..threads = 2;
      _interpreter = Interpreter.fromFile(modelFile, options: options);
      _interpreter!.allocateTensors();

      // ── isolate wrapper ────────────────────────────────────────────────────
      _isolated = await IsolateInterpreter.create(
        address: _interpreter!.address,
      );

      // ── dynamic input tensor inspection ───────────────────────────────────
      final inputTensor = _interpreter!.getInputTensor(0);
      final shape = inputTensor.shape; // e.g. [1, 640, 640, 3]

      if (shape.length != 4) {
        throw StateError(
          'Unexpected input tensor rank ${shape.length} (expected 4)',
        );
      }

      _inputBatch = shape[0];
      _inputH = shape[1];
      _inputW = shape[2];
      _inputC = shape[3];

      if (_inputH <= 0 || _inputW <= 0 || _inputC <= 0) {
        throw StateError(
          'Invalid input dimensions: ${_inputH}×${_inputW}×$_inputC',
        );
      }

      // ── labels ─────────────────────────────────────────────────────────────
      final raw = await labelsFile.readAsString();
      _labels = raw
          .trim()
          .split('\n')
          .where((l) => l.trim().isNotEmpty)
          .toList();

      if (_labels.isEmpty) throw StateError('Labels file is empty');

      _modelInit = true;
      _isProcessing = false;

      log('YOLO: initialized – $modelInfo');
    } catch (e, st) {
      _isProcessing = false;
      _modelInit = false;

      await _isolated?.close();
      _interpreter?.close();
      _isolated = null;
      _interpreter = null;

      log('YOLO: initialization failed\n$e\n$st');
      rethrow;
    }
  }

  /// Release all native resources.
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _isProcessing = true;

    try {
      await _isolated?.close();
      _interpreter?.close();
    } catch (e) {
      log('YOLO: error during dispose – $e');
    } finally {
      _isolated = null;
      _interpreter = null;
      _modelInit = false;
      _isProcessing = false;
    }

    log('YOLO: disposed');
  }

  // ── inference entry-points ─────────────────────────────────────────────────

  /// Run detection on a live [CameraImage] frame.
  Future<List<YoloDetection>> detectFromCameraStream(
    CameraImage image, {
    required bool imageWasTakenAsLandscape,
    required bool landscapeToRight,
    required bool frontCamera,
    double confidenceThreshold = 0.25,
  }) async {
    _assertReady();

    // Convert CameraImage → cv.Mat using your existing helper
    final mat = await _convertCameraImageToMat(
      image,
      frontCamera: frontCamera,
      imageWasTakenAsLandscape: imageWasTakenAsLandscape,
      landscapeToRight: landscapeToRight,
    );

    if (mat == null) {
      log('YOLO: CameraImage → Mat conversion failed');
      return [];
    }

    return _runInference(
      processedMat: mat,
      confidenceThreshold: confidenceThreshold,
    );
  }

  /// Run detection on an image [File].
  Future<List<YoloDetection>> detectFromFile(
    File file, {
    double confidenceThreshold = 0.25,
  }) async {
    _assertReady();

    if (!await file.exists()) {
      log('YOLO: file not found – ${file.path}');
      return [];
    }

    return _runInference(
      imagePath: file.path,
      confidenceThreshold: confidenceThreshold,
    );
  }

  // ── core inference ─────────────────────────────────────────────────────────

  Future<List<YoloDetection>> _runInference({
    String? imagePath,
    cv.Mat? processedMat,
    double confidenceThreshold = 0.25,
  }) async {
    if (_isDisposed || !_modelInit) return [];
    if (_isProcessing) {
      log('YOLO: busy – skipping frame');
      return [];
    }

    _isProcessing = true;

    cv.Mat? src;
    try {
      src = processedMat ?? cv.imread(imagePath!);
      if (src.isEmpty) return [];

      final int originalW = src.cols;
      final int originalH = src.rows;

      // 1. Pre-process → flat buffer
      final inputBuffer = await _preProcess(src);

      // 2. Dynamically build output map from tensor metadata
      final outputMap = _buildOutputMap();

      // 3. Isolated inference
      await _isolated!.runForMultipleInputs([inputBuffer.buffer], outputMap);

      // 4. Parse results
      return _parseOutputs(outputMap, confidenceThreshold, originalW, originalH);
    } catch (e, st) {
      log('YOLO: inference error\n$e\n$st');
      return [];
    } finally {
      if (processedMat == null) src?.dispose();
      _isProcessing = false;
    }
  }

  // ── dynamic output tensor handling ────────────────────────────────────────

  /// Inspect every output tensor at runtime and allocate matching buffers.
  ///
  /// YOLO tflite variants typically expose one of two layouts:
  ///   • SSD-style  : 4 tensors  [boxes, classes, scores, count]
  ///   • YOLOv5/v8  : 1 tensor   [1, num_boxes, 5+num_classes]
  Map<int, Object> _buildOutputMap() {
    final numOutputs = _interpreter!.getOutputTensors().length;
    final map = <int, Object>{};

    for (var i = 0; i < numOutputs; i++) {
      final tensor = _interpreter!.getOutputTensor(i);
      final shape = tensor.shape;
      final type = tensor.type;

      log('YOLO: output[$i] shape=$shape type=$type');

      map[i] = _allocateBuffer(shape);
    }

    return map;
  }

  /// Recursively allocate a nested List structure that matches [shape].
  Object _allocateBuffer(List<int> shape) {
    if (shape.isEmpty) return 0.0;
    if (shape.length == 1) return List<double>.filled(shape[0], 0.0);

    return List.generate(shape[0], (_) => _allocateBuffer(shape.sublist(1)));
  }

  // ── output parsing ─────────────────────────────────────────────────────────

  List<YoloDetection> _parseOutputs(
    Map<int, Object> outputMap,
    double confidenceThreshold,
    int originalW,
    int originalH,
  ) {
    final numOutputs = outputMap.length;

    // ── SSD-style: 4 output tensors ──────────────────────────────────────────
    if (numOutputs == 4) {
      return _parseSsdOutputs(outputMap, confidenceThreshold, originalW, originalH);
    }

    // ── Single-tensor YOLO style ─────────────────────────────────────────────
    if (numOutputs == 1) {
      return _parseSingleTensorOutputs(outputMap, confidenceThreshold, originalW, originalH);
    }

    log('YOLO: unsupported output count ($numOutputs); returning empty list');
    return [];
  }

  /// Parse SSD-style outputs (boxes / classes / scores / count).
  List<YoloDetection> _parseSsdOutputs(
    Map<int, Object> outputMap,
    double confidenceThreshold,
    int originalW,
    int originalH,
  ) {
    try {
      // Tensor 0: [batch, maxDet, 4]  – [top, left, bottom, right] in [0,1]
      final locRaw = ((outputMap[0]! as List).first) as List<dynamic>;

      // Tensor 1: [batch, maxDet]  – class indices
      final clsRaw = ((outputMap[1]! as List).first) as List<dynamic>;

      // Tensor 2: [batch, maxDet]  – confidence scores
      final scrRaw = ((outputMap[2]! as List).first) as List<dynamic>;

      // Tensor 3: scalar or [1]  – number of valid detections
      final rawCount = outputMap[3];
      final numDetections = rawCount is List
          ? (rawCount.first as num).toInt()
          : (rawCount as num).toInt();

      final count = numDetections.clamp(0, scrRaw.length);
      final results = <YoloDetection>[];

      for (var i = 0; i < count; i++) {
        final score = (scrRaw[i] as num).toDouble();
        if (score < confidenceThreshold) continue;

        final classId = (clsRaw[i] as num).toInt();
        if (classId < 0 || classId >= _labels.length) continue;

        final box = locRaw[i] as List<dynamic>;
        // SSD layout: [top, left, bottom, right]
        final top = (box[0] as num).toDouble().clamp(0.0, 1.0) * originalH;
        final left = (box[1] as num).toDouble().clamp(0.0, 1.0) * originalW;
        final bottom = (box[2] as num).toDouble().clamp(0.0, 1.0) * originalH;
        final right = (box[3] as num).toDouble().clamp(0.0, 1.0) * originalW;

        if (bottom <= top || right <= left) continue;

        results.add(
          YoloDetection(
            label: _labels[classId],
            confidence: score,
            boundingBox: Rect.fromLTRB(left, top, right, bottom),
          ),
        );
      }

      final filtered = _nms(results, 0.45); // Apply NMS with 0.45 IoU Threshold
      filtered.sort((a, b) => b.confidence.compareTo(a.confidence));
      log('YOLO (SSD): ${filtered.length} detections (after NMS)');
      return filtered;
    } catch (e, st) {
      log('YOLO: SSD parse error\n$e\n$st');
      return [];
    }
  }

  /// Parse single-tensor YOLO outputs: shape [1, num_classes+5, num_boxes]
  /// or [1, num_boxes, num_classes+5].
  List<YoloDetection> _parseSingleTensorOutputs(
    Map<int, Object> outputMap,
    double confidenceThreshold,
    int originalW,
    int originalH,
  ) {
    try {
      final raw = (outputMap[0]! as List).first as List<dynamic>;
      final results = <YoloDetection>[];

      final firstDim = raw.length;
      final secondDim = (raw.first as List).length;

      bool isTransposed = firstDim < secondDim; // e.g., 84 < 8400
      final numBoxes = isTransposed ? secondDim : firstDim;
      final numFeatures = isTransposed ? firstDim : secondDim;
      
      // YOLOv8/11 models don't have objectness score. The first 4 elements are the box, the rest are classes.
      final numClasses = numFeatures - 4;

      for (var b = 0; b < numBoxes; b++) {
        var bestClass = 0;
        var bestScore = 0.0;
        
        // Find best class
        for (var c = 0; c < numClasses && c < _labels.length; c++) {
          final s = isTransposed 
              ? ((raw[4 + c] as List)[b] as num).toDouble()
              : ((raw[b] as List)[4 + c] as num).toDouble();
          if (s > bestScore) {
            bestScore = s;
            bestClass = c;
          }
        }

        if (bestScore < confidenceThreshold) continue;

        final cx = isTransposed ? ((raw[0] as List)[b] as num).toDouble() : ((raw[b] as List)[0] as num).toDouble();
        final cy = isTransposed ? ((raw[1] as List)[b] as num).toDouble() : ((raw[b] as List)[1] as num).toDouble();
        final w = isTransposed ? ((raw[2] as List)[b] as num).toDouble() : ((raw[b] as List)[2] as num).toDouble();
        final h = isTransposed ? ((raw[3] as List)[b] as num).toDouble() : ((raw[b] as List)[3] as num).toDouble();

        // Coordinates are usually absolute in the model's input size (e.g., 0-640)
        final double left = cx - w / 2.0;
        final double top = cy - h / 2.0;
        final double right = cx + w / 2.0;
        final double bottom = cy + h / 2.0;

        // Map them to original image scale
        final double scaleX = originalW / _inputW;
        final double scaleY = originalH / _inputH;

        results.add(
          YoloDetection(
            label: _labels[bestClass],
            confidence: bestScore,
            boundingBox: Rect.fromLTRB(
              left * scaleX,
              top * scaleY,
              right * scaleX,
              bottom * scaleY,
            ),
          ),
        );
      }

      final filtered = _nms(results, 0.45); // Apply NMS with 0.45 IoU Threshold
      filtered.sort((a, b) => b.confidence.compareTo(a.confidence));
      log('YOLO (single-tensor): ${filtered.length} detections (after NMS)');
      return filtered;
    } catch (e, st) {
      log('YOLO: single-tensor parse error\n$e\n$st');
      return [];
    }
  }

  // ── Non-Maximum Suppression (NMS) ──────────────────────────────────────────

  List<YoloDetection> _nms(List<YoloDetection> boxes, double iouThreshold) {
    if (boxes.isEmpty) return [];

    final Map<String, List<YoloDetection>> byClass = {};
    for (final b in boxes) {
      byClass.putIfAbsent(b.label, () => []).add(b);
    }

    final List<YoloDetection> result = [];
    for (final entry in byClass.entries) {
      final sorted = entry.value..sort((a, b) => b.confidence.compareTo(a.confidence));
      final List<YoloDetection> kept = [];

      for (final box in sorted) {
        bool suppress = false;
        for (final k in kept) {
          if (_iou(box.boundingBox, k.boundingBox) >= iouThreshold) {
            suppress = true;
            break;
          }
        }
        if (!suppress) {
          kept.add(box);
          result.add(box);
        }
      }
    }
    return result;
  }

  double _iou(Rect a, Rect b) {
    final double iL = a.left > b.left ? a.left : b.left;
    final double iT = a.top > b.top ? a.top : b.top;
    final double iR = a.right < b.right ? a.right : b.right;
    final double iB = a.bottom < b.bottom ? a.bottom : b.bottom;

    final double iW = iR - iL;
    final double iH = iB - iT;
    if (iW <= 0 || iH <= 0) return 0.0;

    final double inter = iW * iH;
    final double aArea = a.width * a.height;
    final double bArea = b.width * b.height;
    return inter / (aArea + bArea - inter);
  }

  // ── pre-processing with OpenCV ─────────────────────────────────────────────

  Future<Float32List> _preProcess(cv.Mat src) async {
    cv.Mat? resized;
    cv.Mat? converted;

    try {
      log('YOLO: source image ${src.cols}×${src.rows} ch=${src.channels}');

      // Resize to model input resolution
      resized = cv.resize(src, (
        _inputW,
        _inputH,
      ), interpolation: cv.INTER_LINEAR);

      // Normalise colour space → RGB
      if (resized.channels == 3) {
        converted = cv.cvtColor(resized, cv.COLOR_BGR2RGB);
      } else if (resized.channels == 4) {
        converted = cv.cvtColor(resized, cv.COLOR_BGRA2RGB);
      } else {
        converted = resized.clone();
      }

      final bufferSize = _inputW * _inputH * _inputC;
      final buffer = Float32List(bufferSize);
      final data = converted.data;

      if (data.length < bufferSize) {
        throw StateError(
          'Mat data too small: got ${data.length}, expected $bufferSize',
        );
      }

      for (var i = 0; i < bufferSize; i++) {
        buffer[i] = data[i] / 255.0; // Normalize [0-255] to [0.0-1.0] for Float32
      }

      log('YOLO: pre-processed → ${_inputW}×${_inputH} ($bufferSize elements)');
      return buffer;
    } catch (e, st) {
      log('YOLO: pre-process error\n$e\n$st');
      rethrow;
    } finally {
      resized?.dispose();
      converted?.dispose();
    }
  }

  // ── helpers ────────────────────────────────────────────────────────────────

  void _assertReady() {
    if (_isDisposed) throw StateError('YoloModelManager has been disposed');
    if (!_modelInit) throw StateError('YoloModelManager not initialized');
  }

  /// Stub – replace with your actual convertCameraImageToMat implementation.
  Future<cv.Mat?> _convertCameraImageToMat(
    CameraImage image, {
    required bool frontCamera,
    required bool imageWasTakenAsLandscape,
    required bool landscapeToRight,
  }) async {
    if (image.format.group != ImageFormatGroup.yuv420) {
      log('YOLO: Image format is not YUV420');
      return null;
    }

    final args = {
      'yBytes': image.planes[0].bytes,
      'uBytes': image.planes[1].bytes,
      'vBytes': image.planes[2].bytes,
      'yRowStride': image.planes[0].bytesPerRow,
      'uvRowStride': image.planes[1].bytesPerRow,
      'uvPixelStride': image.planes[1].bytesPerPixel ?? 1,
      'width': image.width,
      'height': image.height,
      'frontCamera': frontCamera,
    };

    final jpgBytes = await compute(_processCameraImageIsolate, args);
    return cv.imdecode(jpgBytes, cv.IMREAD_COLOR);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CameraImage Processing Helpers
// ─────────────────────────────────────────────────────────────────────────────

Future<Uint8List> _processCameraImageIsolate(Map<String, dynamic> msg) async {
  final Uint8List yBytes = msg['yBytes'];
  final Uint8List uBytes = msg['uBytes'];
  final Uint8List vBytes = msg['vBytes'];
  final int srcW = msg['width'];
  final int srcH = msg['height'];
  final bool frontCamera = msg['frontCamera'];
  final int yRowStride = msg['yRowStride'];
  final int uvRowStride = msg['uvRowStride'];
  final int uvPixelStride = msg['uvPixelStride'];

  final Uint8List rgb = _yuvToRgb(
    yBytes: yBytes,
    uBytes: uBytes,
    vBytes: vBytes,
    width: srcW,
    height: srcH,
    yRowStride: yRowStride,
    uvRowStride: uvRowStride,
    uvPixelStride: uvPixelStride,
  );

  img.Image srcImage = img.Image.fromBytes(
    width: srcW,
    height: srcH,
    bytes: rgb.buffer,
    numChannels: 3,
    order: img.ChannelOrder.rgb,
  );

  srcImage = frontCamera
      ? img.copyRotate(srcImage, angle: -90)
      : img.copyRotate(srcImage, angle: 90);

  if (frontCamera) {
    srcImage = img.flipHorizontal(srcImage);
  }

  return Uint8List.fromList(img.encodeJpg(srcImage, quality: 100));
}

Uint8List _yuvToRgb({
  required Uint8List yBytes,
  required Uint8List uBytes,
  required Uint8List vBytes,
  required int width,
  required int height,
  required int yRowStride,
  required int uvRowStride,
  required int uvPixelStride,
}) {
  final Uint8List rgb = Uint8List(width * height * 3);
  int dst = 0;
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final int yVal = yBytes[y * yRowStride + x] & 0xFF;
      final int uvRow = y >> 1;
      final int uvCol = x >> 1;
      final int uvIdx = uvRow * uvRowStride + uvCol * uvPixelStride;
      final int uVal = uvIdx < uBytes.length ? (uBytes[uvIdx] & 0xFF) - 128 : 0;
      final int vVal = uvIdx < vBytes.length ? (vBytes[uvIdx] & 0xFF) - 128 : 0;
      rgb[dst++] = (yVal + 1.370705 * vVal).round().clamp(0, 255);
      rgb[dst++] = (yVal - 0.337633 * uVal - 0.698001 * vVal).round().clamp(
        0,
        255,
      );
      rgb[dst++] = (yVal + 1.732446 * uVal).round().clamp(0, 255);
    }
  }
  return rgb;
}
