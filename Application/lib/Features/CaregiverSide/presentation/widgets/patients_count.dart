import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/all_patients_cubit/all_patients_state.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

import '../../cubit/all_patients_cubit/all_patients_cubit.dart';

class PatientsCount extends StatelessWidget {
  const PatientsCount({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: BlocBuilder<AllPatientsCubit, AllPatientsState>(
        builder: (context, state) {
          int count = 0;
          if (state is AllPatientsLoaded) {
            count = state.patients.length;
          }
          return Text(
            "$count Patients under your care",
            style: AppStyles.styleNormalMediumDarkGray16(context),
          );
        },
      ),
    );
  }
}