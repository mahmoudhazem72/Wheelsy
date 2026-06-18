import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_cubit_state.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/custom_camera_button.dart';
import 'package:wheelsy_version1_app/Features/VoiceControl/speech_command_widget.dart';

class CameraControllerButtons extends StatelessWidget {
  const CameraControllerButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CameraCubit, CameraState>(
      builder: (context, state) {
        if (state is! CameraReady) {
          return Container(); //? Hide controls when camera not ready
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SpeechCommandWidget(isMicOn: state.isMicOn),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CustomCameraButton(
                    icon: state.isCameraOn ? Icons.videocam : Icons.videocam_off,
                    text: 'Camera ${state.isCameraOn ? 'On' : 'Off'}',
                    isActive: state.isCameraOn,
                    onTap: () => context.read<CameraCubit>().toggleCamera(),
                  ),

                  CustomCameraButton(
                    icon: state.isMicOn ? Icons.mic : Icons.mic_off,
                    text: 'Mic ${state.isMicOn ? 'On' : 'Off'}',
                    isActive: state.isMicOn,
                    onTap: () => context.read<CameraCubit>().toggleMic(),
                  ),
                  CustomCameraButton(
                    icon: Icons.emergency_outlined,
                    text: 'Emergency',
                    isActive: true,
                    onTap: (){},
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
