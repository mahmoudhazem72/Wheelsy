import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewState extends StatelessWidget {
  const CameraPreviewState({
    super.key,
    required this.cameraController,
  });
  final CameraController cameraController;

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
          child: CameraPreview(cameraController),
        ),
      ),
    );
  }
}

