import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/caregiver_view_body.dart';

import '../../cubit/caregiver_cubit/caregiver_dashboard_cubit.dart';

class CaregiverView extends StatelessWidget {
  const CaregiverView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CaregiverDashboardCubit(),
      child: const CaregiverViewBody(),
    );
  }
}

