import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/utiles/models/patient_model.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class LocationPlace extends StatelessWidget {
  const LocationPlace({
    super.key,
    required this.patient,
  });

  final PatientModel patient;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.forthColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              "Location",
              style: AppStyles.styleNormalDarkNavy13(context),
            ),
            const SizedBox(height: 4),
            Text(
              patient.location,
              style: AppStyles.styleW700MediumDarkNavy16(context),
            ),
          ],
        ),
      ),
    );
  }
}