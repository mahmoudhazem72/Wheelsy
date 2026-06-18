import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/utiles/models/patient_model.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class NameAndAgeOfPatient extends StatelessWidget {
  const NameAndAgeOfPatient({
    super.key,
    required this.patient,
  });

  final PatientModel patient;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            patient.name,
            style: AppStyles.styleW600Navy17(context),
          ),
          Text(
            "${patient.age} years-male",
            style: AppStyles.styleNormalLightGray14(context).copyWith(color: AppColors.kMediumGrey),
          ),
        ],
      ),
    );
  }
}
