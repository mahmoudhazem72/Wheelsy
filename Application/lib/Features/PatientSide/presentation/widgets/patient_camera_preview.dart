import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../Features/vision_detection/cubit/vision_detection_cubit.dart';
import '../../../../Features/vision_detection/cubit/vision_detection_state.dart';
import 'camera_preview_state.dart';
import 'patient_camera_error.dart';
import 'patient_camera_loading.dart';
import 'patient_camera_off_state.dart';

class PatientCameraPreview extends StatelessWidget {
  const PatientCameraPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VisionDetectionCubit, VisionDetectionState>(
      builder: (context, state) {
        if (state is VisionDetectionLoading || state is VisionDetectionInitial) {
          return PatientCameraLoading();
        }

        if (state is VisionDetectionError) {
          return PatientCameraError(message: state.message);
        }

        if (state is VisionDetectionActive) {
          if (!state.isCameraOn) {
            return PatientCameraOffState();
          }
          return CameraPreviewState(cameraController: state.controller);
        }

        if (state is VisionDetectionReady) {
          return CameraPreviewState(cameraController: state.controller);
        }

        return PatientCameraLoading();
      },
    );
  }
}
