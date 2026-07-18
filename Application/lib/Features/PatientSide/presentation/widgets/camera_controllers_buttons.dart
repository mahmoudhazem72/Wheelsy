import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../Core/routing/app_routes.dart';
import '../../../../Core/services/ai_coordinator_service.dart';
import '../../../../Features/vision_detection/cubit/vision_detection_cubit.dart';
import '../../../../Features/vision_detection/cubit/vision_detection_state.dart';
import '../../../../Features/voice_recognition/cubit/voice_recognition_cubit.dart';
import '../../../../Features/voice_recognition/cubit/voice_recognition_state.dart';
import 'custom_camera_button.dart';

class CameraControllerButtons extends StatelessWidget {
  const CameraControllerButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VisionDetectionCubit, VisionDetectionState>(
      builder: (context, visionState) {
        if (visionState is! VisionDetectionActive) {
          return const SizedBox.shrink();
        }

        return BlocBuilder<VoiceRecognitionCubit, VoiceRecognitionState>(
          builder: (context, voiceState) {
            final isMicOn = voiceState is VoiceRecognitionListening;
            final isCameraOn = visionState.isCameraOn;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CustomCameraButton(
                        icon: isCameraOn ? Icons.videocam : Icons.videocam_off,
                        text: 'Camera ${isCameraOn ? 'On' : 'Off'}',
                        isActive: isCameraOn,
                        onTap: () {
                          context.read<VisionDetectionCubit>().toggleCamera();
                        },
                      ),
                      CustomCameraButton(
                        icon: isMicOn ? Icons.mic : Icons.mic_off,
                        text: 'Mic ${isMicOn ? 'On' : 'Off'}',
                        isActive: isMicOn,
                        onTap: () {
                          context.read<VoiceRecognitionCubit>().toggleListening(!isMicOn);
                        },
                      ),
                      CustomCameraButton(
                        icon: Icons.emergency_outlined,
                        text: 'Emergency',
                        isActive: true,
                        onTap: () {
                          AiCoordinatorService().emergencyStop(reason: 'manual button');
                          context.go(AppRoutes.emergency);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
