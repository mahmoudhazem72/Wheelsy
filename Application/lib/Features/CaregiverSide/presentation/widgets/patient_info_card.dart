import 'package:flutter/material.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/themes/app_styles.dart';
import '../../cubit/caregiver_cubit/caregiver_dashboard_state.dart';
import 'active_icon.dart';
import 'person_icon.dart';
import 'styled_card.dart';

class PatientInfoCard extends StatelessWidget {
  final CaregiverDashboardLoaded state;
  const PatientInfoCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return StyledCard(
      color: AppColors.kWhite,
      child: Row(
        children: [
          PersonIcon(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.patientName,
                  style: AppStyles.styleW600Navy17(context).copyWith(color: AppColors.secondaryColor2),
                ),
                Text(
                  "${state.age} years - ${state.gender}",
                  style: AppStyles.styleNormalLightGray14(context),
                ),
                Text(
                  state.email,
                  style: AppStyles.styleNormalLightGray14(context),
                ),
              ],
            ),
          ),
          ActiveIcon(),
        ],
      ),
    );
  }
}

