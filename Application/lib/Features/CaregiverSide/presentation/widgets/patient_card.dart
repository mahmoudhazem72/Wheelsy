import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Core/utiles/models/patient_model.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_cubit.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_state.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

import 'active_icon.dart';
import 'battery_percentage.dart';
import 'location_place.dart';
import 'name_and_age_of_patient.dart';
import 'person_icon.dart';

class PatientCard extends StatelessWidget {
  final PatientModel patient;
  const PatientCard({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Update the cubit and pop back to the existing CaregiverHome
        final cubit = context.read<CaregiverDashboardCubit>();
        cubit.loadPatientByModel(patient);
        Navigator.pop(context); // Go back to the existing CaregiverView
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.kMediumGrey.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Name + Active
            Row(
              children: [
                PersonIcon(),
                const SizedBox(width: 16),
                NameAndAgeOfPatient(patient: patient),
                ActiveIcon(),
              ],
            ),
            const SizedBox(height: 16),
            // Battery + Location
            Row(
              children: [
                BatteryPercentage(patient: patient),
                const SizedBox(width: 12),
                LocationPlace(patient: patient),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
