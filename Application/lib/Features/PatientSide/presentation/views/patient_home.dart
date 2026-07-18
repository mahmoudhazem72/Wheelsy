// patient_home.dart
// ============================================================
//  LIFECYCLE CONTRACT
//  ──────────────────
//  inactive   → do nothing (notification shade / overlay)
//  paused     → pause camera only  (no BLE disconnect, no model reload)
//  resumed    → resume camera only if it was previously paused
//
//  Services that NEVER restart on lifecycle:
//    • BleService        (stays connected)
//    • VoiceRecognition  (stays initialized, Vosk model stays in RAM)
//    • AiCoordinator     (stays alive, no state reset)
//    • ML Kit detectors  (stay initialized inside VisionDetectionService)
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../Core/services/ble_service.dart';
import '../../../../Core/services/service_locator.dart';
import '../../../../Core/services/ws_client_service.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Features/vision_detection/cubit/vision_detection_cubit.dart';
import '../../../../Features/vision_detection/data/vision_detection_service.dart';
import '../../../../Features/voice_recognition/cubit/voice_recognition_cubit.dart';
import '../../../../Features/voice_recognition/data/voice_recognition_service.dart';
import '../../cubit/patient_home_cubit.dart';
import '../widgets/patient_home_body.dart';

class PatientHome extends StatefulWidget {
  const PatientHome({super.key});

  @override
  State<PatientHome> createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> with WidgetsBindingObserver {
  // ── Cubits ─────────────────────────────────────────────────────────────────
  late VisionDetectionCubit _visionCubit;
  late VoiceRecognitionCubit _voiceCubit;
  late PatientHomeCubit _patientHomeCubit;

  // ── Guards ─────────────────────────────────────────────────────────────────
  bool _permissionDialogActive = false;
  bool _cameraPausedByLifecycle = false;

  @override
  void initState() {
    super.initState();

    // Cubits are created once and survive the entire page lifetime.
    _visionCubit = VisionDetectionCubit(sl<VisionDetectionService>())
      ..initializeCamera();
    _voiceCubit = VoiceRecognitionCubit(sl<VoiceRecognitionService>())
      ..initEngine();
    _patientHomeCubit = PatientHomeCubit();

    WidgetsBinding.instance.addObserver(this);

    // Delay BLE + WS connection until after first frame so camera initializes first
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(
        const Duration(seconds: 2),
        _requestPermissionsAndConnect,
      );
    });
  }

  Future<void> _requestPermissionsAndConnect() async {
    _permissionDialogActive = true;

    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.location,
      Permission.microphone,
    ].request();

    _permissionDialogActive = false;
    BleService().connect();
    WsClientService().connect();

    // Start voice listening after mic permission is granted
    if (mounted) {
      _voiceCubit.toggleListening(true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Permission dialogs fire inactive briefly — ignore completely
    if (_permissionDialogActive) return;

    // inactive = notification shade pulled down / overlay shown
    // RULE: Do nothing. Camera, BLE, Voice, AI all stay running.
    if (state == AppLifecycleState.inactive) return;

    if (state == AppLifecycleState.paused) {
      // App truly backgrounded — pause camera only, leave everything else alone.
      _cameraPausedByLifecycle = true;
      _visionCubit.pauseCamera();
      // Voice recognition continues in background for safety awareness
    } else if (state == AppLifecycleState.resumed) {
      // Only restart the camera if WE paused it for a lifecycle reason.
      if (_cameraPausedByLifecycle) {
        _cameraPausedByLifecycle = false;
        _visionCubit.resumeCamera();
      }
      // If camera was not paused (e.g., notification shade) → do nothing
    }
  }

  @override
  void dispose() {
    BleService().disconnect();
    WsClientService().disconnect();
    WidgetsBinding.instance.removeObserver(this);
    _visionCubit.close();
    _voiceCubit.close();
    _patientHomeCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _visionCubit),
        BlocProvider.value(value: _voiceCubit),
        BlocProvider.value(value: _patientHomeCubit),
      ],
      child: const Scaffold(
        backgroundColor: AppColors.kBlack,
        body: PatientHomeBody(),
      ),
    );
  }
}
