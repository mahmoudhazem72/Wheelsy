import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_cubit_state.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/camera_preview_state.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/patient_camera_error.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/patient_camera_loading.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/patient_camera_off_state.dart';

class PatientCameraPreview extends StatelessWidget {
  const PatientCameraPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CameraCubit, CameraState>(
      builder: (context, state) {
        if (state is CameraLoading) {
          return PatientCameraLoading();
        }

        if (state is CameraError) {
          return PatientCameraError(message: state.message);
        }

        if (state is CameraReady) {
          if (!state.isCameraOn) {
            return PatientCameraOffState();
          }
          return CameraPreviewState(
            cameraController: state.controller,
            detections: state.detections,
            imageSize: state.imageSize,
          );
        }

        return PatientCameraLoading();
      },
    );
  }
}
