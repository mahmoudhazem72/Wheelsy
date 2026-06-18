import 'package:flutter/services.dart' show Rect;

class YoloDetection {
  final Rect boundingBox; // in original-image pixel coords
  final String label;
  final double confidence;

  const YoloDetection({
    required this.boundingBox,
    required this.label,
    required this.confidence,
  });

  @override
  String toString() =>
      'YoloDetection(label=$label, conf=${confidence.toStringAsFixed(2)}, box=$boundingBox)';
}
