import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/emergency_alert_cubit.dart';
import '../widgets/emergency_alert_view_body.dart';

class EmergencyAlertView extends StatelessWidget {
  const EmergencyAlertView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmergencyAlertCubit(),
      child: const EmergencyAlertViewBody(),
    );
  }
}


