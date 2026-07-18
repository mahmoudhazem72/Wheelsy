import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Features/vision_detection/cubit/vision_detection_cubit.dart';
import '../../Features/vision_detection/cubit/vision_detection_state.dart';
import '../../Features/vision_detection/data/vision_detection_service.dart';
import '../../Features/voice_recognition/cubit/voice_recognition_cubit.dart';
import '../../Features/voice_recognition/cubit/voice_recognition_state.dart';
import '../../Features/voice_recognition/data/voice_recognition_service.dart';
import '../services/ai_coordinator_service.dart';
import '../services/service_locator.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// Usage Example
/// ─────────────────────────────────────────────────────────────────────────────
/// This file demonstrates how to initialize, configure, and consume the new
/// Wheelsy AI stack (Google ML Kit vision + Vosk offline speech + AI Coordinator).
/// ─────────────────────────────────────────────────────────────────────────────

class WheelsyAiUsageExamplePage extends StatelessWidget {
  const WheelsyAiUsageExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Instantiate the cubits with injected services from the service locator
        BlocProvider<VisionDetectionCubit>(
          create: (context) => VisionDetectionCubit(sl<VisionDetectionService>())
            ..initializeCamera(),
        ),
        BlocProvider<VoiceRecognitionCubit>(
          create: (context) => VoiceRecognitionCubit(sl<VoiceRecognitionService>())
            ..initEngine(),
        ),
      ],
      child: const _AiControlView(),
    );
  }
}

class _AiControlView extends StatefulWidget {
  const _AiControlView();

  @override
  State<_AiControlView> createState() => _AiControlViewState();
}

class _AiControlViewState extends State<_AiControlView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // ── LIFECYCLE CONTRACT ───────────────────────────────────────────────────
    // inactive: Swiping notification shade / overlays. Do nothing.
    if (state == AppLifecycleState.inactive) return;

    final visionCubit = context.read<VisionDetectionCubit>();

    if (state == AppLifecycleState.paused) {
      // App backgrounded: Pause camera to release native hooks, keep BLE/Vosk loaded.
      visionCubit.pauseCamera();
    } else if (state == AppLifecycleState.resumed) {
      // App foregrounded: Resume image stream seamlessly.
      visionCubit.resumeCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Wheelsy AI Control Panel'),
        backgroundColor: Colors.grey[900],
      ),
      body: Column(
        children: [
          // ── Camera Preview & Obstacle Overlays ──────────────────────────────
          Expanded(
            flex: 3,
            child: BlocBuilder<VisionDetectionCubit, VisionDetectionState>(
              builder: (context, state) {
                if (state is VisionDetectionLoading ||
                    state is VisionDetectionInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (state is VisionDetectionError) {
                  return Center(
                    child: Text(
                      'Error: ${state.message}',
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  );
                }

                if (state is VisionDetectionActive) {
                  final result = state.obstacleResult;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Render native camera preview
                      // Note: CameraPreviewState/CameraPreview can be used here.
                      // For illustration, a mock preview is drawn if camera is toggled off
                      if (!state.isCameraOn)
                        Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: Icon(Icons.videocam_off,
                                color: Colors.white, size: 64),
                          ),
                        )
                      else
                        const Center(
                          child: Text(
                            'Camera Preview Active',
                            style: TextStyle(color: Colors.green),
                          ),
                        ),

                      // Draw horizontal boundary indicators for Left/Center/Right zone feedback
                      _buildZoneBoundaryLines(),

                      // Display warning overlay when obstacle is detected
                      if (result.detected)
                        _buildWarningOverlay(result.zone, result.objects),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),

          // ── Coordinator Decision State Banner ──────────────────────────────
          StreamBuilder<CoordinatorState>(
            stream: AiCoordinatorService().stateStream,
            builder: (context, snapshot) {
              final coordState = snapshot.data;
              final command = coordState?.lastSentCommand ?? 'None';
              final isObstacle = coordState?.obstacleDetected ?? false;
              final zone = coordState?.obstacleZone.name ?? 'none';

              return Container(
                padding: const EdgeInsets.all(16),
                color: isObstacle ? Colors.red.withOpacity(0.2) : Colors.grey[900],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Last BLE Command: $command',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Latest Voice: ${coordState?.latestVoiceCommand ?? "None"}',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isObstacle ? 'Obstacle Detected!' : 'Path Clear',
                          style: TextStyle(
                            color: isObstacle ? Colors.red : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Zone: $zone',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          // ── System Toggles (Microphone, Camera, Emergency Stop) ─────────────
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: Colors.grey[950],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Camera Toggle Button
                  BlocBuilder<VisionDetectionCubit, VisionDetectionState>(
                    builder: (context, state) {
                      final isOn =
                          state is VisionDetectionActive ? state.isCameraOn : false;
                      return _buildControlButton(
                        icon: isOn ? Icons.videocam : Icons.videocam_off,
                        label: 'Camera',
                        isActive: isOn,
                        onTap: () {
                          context.read<VisionDetectionCubit>().toggleCamera();
                        },
                      );
                    },
                  ),

                  // Microphone Toggle Button
                  BlocBuilder<VoiceRecognitionCubit, VoiceRecognitionState>(
                    builder: (context, state) {
                      final isOn = state is VoiceRecognitionListening;
                      return _buildControlButton(
                        icon: isOn ? Icons.mic : Icons.mic_off,
                        label: 'ASR Mic',
                        isActive: isOn,
                        onTap: () {
                          context
                              .read<VoiceRecognitionCubit>()
                              .toggleListening(!isOn);
                        },
                      );
                    },
                  ),

                  // Emergency Stop Button
                  _buildControlButton(
                    icon: Icons.emergency,
                    label: 'Stop',
                    isActive: true,
                    color: Colors.red,
                    onTap: () {
                      AiCoordinatorService()
                          .emergencyStop(reason: 'manual emergency click');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    Color? color,
  }) {
    final activeColor = color ?? Colors.greenAccent;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: isActive
                ? activeColor.withOpacity(0.2)
                : Colors.grey[800],
            child: Icon(
              icon,
              color: isActive ? activeColor : Colors.grey[400],
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildZoneBoundaryLines() {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Stack(
            children: [
              // Left division line (30%)
              Positioned(
                left: w * 0.3,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 1,
                  color: Colors.white24,
                ),
              ),
              // Right division line (70%)
              Positioned(
                left: w * 0.7,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 1,
                  color: Colors.white24,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWarningOverlay(String zone, List<String> objects) {
    return Positioned(
      bottom: 24,
      left: 24,
      right: 24,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'OBSTACLE IN TRAVEL PATH!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Zone: ${zone.toUpperCase()} | Detected: ${objects.join(", ")}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
