import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/card_action_buttons.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/caregiver_avatar_with_indicator.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class CaregiverCard extends StatelessWidget {
  final String name;
  final String ageGender;
  final bool isActive;
  final VoidCallback onLeave;

  const CaregiverCard({
    super.key,
    required this.name,
    required this.ageGender,
    required this.isActive,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with online indicator
          CaregiverAvatarWithIndicator(isActive: isActive),

          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppStyles.styleW700MediumDarkNavy16(context).copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  ageGender,
                  style: AppStyles.styleW600MediumDarkNavy14(context).copyWith(color: AppColors.kMediumGrey),
                ),

              ],
            ),
          ),

          // Action Buttons
          CardActionButtons(onLeave: onLeave, isActive: isActive),
        ],
      ),
    );
  }
}



