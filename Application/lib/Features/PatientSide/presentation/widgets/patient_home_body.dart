import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/camera_controllers_buttons.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/patient_camera_preview.dart' show PatientCameraPreview;
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/patient_header.dart';

import 'camera_controllers_buttons.dart';
import 'patient_camera_preview.dart';
import 'patient_header.dart';

class PatientHomeBody extends StatelessWidget {
  const PatientHomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          //? Header
          PatientHeader(),

          //? Camera Preview
          Expanded(child: PatientCameraPreview()),

          //? Controls
          CameraControllerButtons(),
        ],
      ),
    );
  }
}
