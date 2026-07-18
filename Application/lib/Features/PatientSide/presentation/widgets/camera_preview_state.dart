import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/helper/model_helper_files/yolo_detection.dart';

class CameraPreviewState extends StatelessWidget {
  const CameraPreviewState({
    super.key,
    required this.cameraController,
    required this.detections,
    required this.imageSize,
  });
  final CameraController cameraController;
  final List<YoloDetection> detections;
  final Size imageSize;

  @override
  Widget build(BuildContext context) {
    final double baseAspect = cameraController.value.aspectRatio;
    final bool isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final double aspect = isPortrait ? 1 / baseAspect : baseAspect;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: aspect,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CameraPreview(cameraController),
              if (detections.isNotEmpty && imageSize != Size.zero)
                CustomPaint(
                  painter: DetectionPainter(
                    detections: detections,
                    imageSize: imageSize,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetectionPainter extends CustomPainter {
  final List<YoloDetection> detections;
  final Size imageSize;

  DetectionPainter({required this.detections, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / imageSize.width;
    final double scaleY = size.height / imageSize.height;

    final Paint boxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.redAccent;

    final TextPainter textPainter = TextPainter(
      textAlign: TextAlign.left,
      textDirection: TextDirection.ltr,
    );

    double globalYOffset = 10.0;

    for (final det in detections) {
      if (det.label.startsWith('BOX_')) {
        final label = det.label.replaceFirst('BOX_', '');
        
        final left = det.boundingBox.left * scaleX;
        final top = det.boundingBox.top * scaleY;
        final right = det.boundingBox.right * scaleX;
        final bottom = det.boundingBox.bottom * scaleY;

        canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), boxPaint);

        textPainter.text = TextSpan(
          text: '$label ${(det.confidence * 100).toStringAsFixed(0)}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            backgroundColor: Colors.black54,
          ),
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(left, top));
      } else {
        textPainter.text = TextSpan(
          text: '${det.label} ${(det.confidence * 100).toStringAsFixed(0)}%',
          style: const TextStyle(
            color: Colors.greenAccent,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            backgroundColor: Colors.black87,
          ),
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(10, globalYOffset));
        globalYOffset += 24;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DetectionPainter oldDelegate) => true;
}
