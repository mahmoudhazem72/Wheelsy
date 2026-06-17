// import 'dart:async';
// import 'dart:developer';
// import 'dart:isolate';
// import 'package:camera/camera.dart';
// import 'package:final_model_detection/model_helper_files/yolo_detection.dart';
// import 'package:final_model_detection/model_helper_files/yolo_isolate_worker.dart';
// import 'package:final_model_detection/yolo_detection_manager.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/services.dart' show rootBundle, Size;

// class YoloDetectionManager {
//   final String modelPath;
//   final double confThreshold;
//   final double nmsThreshold;
//   final OnObjectsDetected? onObjectsDetected;

//   YoloDetectionManager({
//     required this.modelPath,
//     this.confThreshold = 0.25,
//     this.nmsThreshold = 0.45,
//     this.onObjectsDetected,
//   });

//   YoloIsolateWorker? _worker;
//   bool _initialized = false;

//   bool get ready => _initialized && (_worker?.ready ?? false);

//   Future<void> init() async {
//     if (_initialized) return;
//     final ByteData byteData = await rootBundle.load(modelPath);
//     final Uint8List modelBytes = byteData.buffer.asUint8List();

//     _worker = YoloIsolateWorker(
//       confThreshold: confThreshold,
//       nmsThreshold: nmsThreshold,
//     );
//     await _worker!.start(modelBytes);
//     _initialized = true;
//     debugPrint('[YoloDetectionManager] Initialized ✅');
//   }

//   Future<void> dispose() async {
//     _initialized = false;
//     await _worker?.stop();
//     _worker = null;
//   }

//   Future<void> process(CameraImage image, {required bool frontCamera}) async {
//     log('check detection:  process ready $ready ------process-------');

//     if (!ready) return;

//     // ✅ FIX: نحسب الـ imageSize بعد الدوران لأن الكاميرا ترسل الصورة مُدارة
//     // على Android الصورة تأتي بـ width=640, height=480 لكنها في الحقيقة portrait
//     // أي العرض الحقيقي = height والارتفاع الحقيقي = width
//     try {
//       final bool isAndroidPortrait =
//           defaultTargetPlatform == TargetPlatform.android;
//       final Size imageSize = isAndroidPortrait
//           ? Size(image.height.toDouble(), image.width.toDouble())
//           : Size(image.width.toDouble(), image.height.toDouble());

//       // ✅ FIX: نُرسل بيانات YUV الخام للـ Isolate ونُحوّلها هناك
//       final List<PlaneData> planes = image.planes
//           .map(
//             (p) => PlaneData(
//               bytes: p.bytes,
//               bytesPerRow: p.bytesPerRow,
//               bytesPerPixel: p.bytesPerPixel ?? 1,
//             ),
//           )
//           .toList();

//       final List<YoloDetection> detections = await _worker!.detect(
//         planes: planes,
//         width: image.width,
//         height: image.height,
//         frontCamera: frontCamera,
//         rotateForAndroid: isAndroidPortrait,
//       );
//       log(
//         'check detection:  process detections $detections ------ RESULT-------',
//       );
//       onObjectsDetected?.call(detections, imageSize);
//     } catch (e) {
//       log('check detection:  process error $e ------process-------');
//     }
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // DTO لنقل بيانات الـ planes عبر الـ Isolate
// // ─────────────────────────────────────────────────────────────────────────────

// class PlaneData {
//   final Uint8List bytes;
//   final int bytesPerRow;
//   final int bytesPerPixel;
//   const PlaneData({
//     required this.bytes,
//     required this.bytesPerRow,
//     required this.bytesPerPixel,
//   });
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Isolate args DTO
// // ─────────────────────────────────────────────────────────────────────────────

// class IsolateArgs {
//   final SendPort sendPort;
//   final TransferableTypedData modelBytes;
//   final double confThreshold;
//   final double nmsThreshold;
//   const IsolateArgs({
//     required this.sendPort,
//     required this.modelBytes,
//     required this.confThreshold,
//     required this.nmsThreshold,
//   });
// }
