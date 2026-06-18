// patient_home.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_home_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/patient_home_body.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/Core/services/ble_service.dart';

class PatientHome extends StatefulWidget {
  const PatientHome({super.key});

  @override
  State<PatientHome> createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> with WidgetsBindingObserver {
  late CameraCubit _cameraCubit;
  late PatientHomeCubit _patientHomeCubit;

  // Tracks whether we are going through a permission dialog (which triggers
  // inactive briefly but must NOT stop the camera)
  bool _permissionDialogActive = false;

  @override
  void initState() {
    super.initState();
    _cameraCubit = CameraCubit()..initializeCamera();
    _patientHomeCubit = PatientHomeCubit();
    WidgetsBinding.instance.addObserver(this);

    // Delay BLE permission request to AFTER the first frame so the camera
    // has already started initializing. The 2-second delay also ensures the
    // permission dialog does not appear before the camera preview is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), _requestPermissionsAndConnect);
    });
  }

  Future<void> _requestPermissionsAndConnect() async {
    // Mark that we are about to show a system dialog so lifecycle observer
    // won't treat the resulting "inactive" state as a real app pause.
    _permissionDialogActive = true;

    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.location,
    ].request();

    _permissionDialogActive = false;
    BleService().connect();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ignore lifecycle changes caused by permission dialogs (they only go
    // inactive, not paused). Stop the camera only on a real app pause.
    if (_permissionDialogActive) return;

    if (state == AppLifecycleState.paused) {
      _cameraCubit.stopStreaming();
    } else if (state == AppLifecycleState.resumed) {
      _cameraCubit.initializeCamera();
    }
  }

  @override
  void dispose() {
    BleService().disconnect();
    WidgetsBinding.instance.removeObserver(this);
    _cameraCubit.close();
    _patientHomeCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cameraCubit),
        BlocProvider.value(value: _patientHomeCubit),
      ],
      child: const Scaffold(
        backgroundColor: AppColors.kBlack,
        body: PatientHomeBody(),
      ),
    );
  }
}
