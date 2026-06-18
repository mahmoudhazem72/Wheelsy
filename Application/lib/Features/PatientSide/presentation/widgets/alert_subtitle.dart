import 'package:flutter/material.dart';

import '../../../../Core/themes/app_colors.dart';

class AlertSubtitle extends StatelessWidget {
  const AlertSubtitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kEmergencyBorder, width: 1),
      ),
      child: Row(
        children: [
          // Person icon box
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.kEmergencyRed.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.person_pin_rounded,
              color: AppColors.kEmergencyRed,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Text
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your caregiver has been notified',
                  style: TextStyle(
                    color: AppColors.kEmergencyTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Location & status shared automatically',
                  style: TextStyle(
                    color: AppColors.kEmergencyTextSub,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          // Success check
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.kEmergencySuccessGreen,
            size: 22,
          ),
        ],
      ),
    );
  }
}