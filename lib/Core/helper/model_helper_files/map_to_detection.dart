// import 'package:final_model_detection/model_helper_files/yolo_detection.dart';
// import 'package:flutter/services.dart' show Rect;

// YoloDetection mapToDetection(Map<String, dynamic> m) {
//   final box = m['box'] as List<dynamic>;
//   return YoloDetection(
//     label: m['label'] as String,
//     confidence: (m['conf'] as num).toDouble(),
//     boundingBox: Rect.fromLTRB(
//       (box[0] as num).toDouble(),
//       (box[1] as num).toDouble(),
//       (box[2] as num).toDouble(),
//       (box[3] as num).toDouble(),
//     ),
//   );
// }