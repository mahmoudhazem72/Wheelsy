import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class CardActionButtons extends StatelessWidget {
  const CardActionButtons({
    super.key,
    required this.onLeave,
    required this.isActive,
  });

  final VoidCallback onLeave;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Leave Button
        GestureDetector(
          onTap: onLeave,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.kRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.kRed.shade200),
            ),
            child: Text(
              'Leave',
              style: AppStyles.style12W600(context).copyWith(color: AppColors.kRed.shade600)
            ),
          ),
        ),
    
        const SizedBox(height: 8),
    
        // Status Badge
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: isActive ? AppColors.kGreen.withOpacity(0.1) : AppColors.kGrey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? AppColors.kGreen.shade300
                  : AppColors.kGrey.shade300,
            ),
          ),
          child: Text(
            isActive ? 'Active' : 'Inactive',
            style: AppStyles.style12W600(context).copyWith(
              color: isActive ? AppColors.kGreen.shade600 : AppColors.kGrey.shade600,
            ),
          ),
        ),
      ],
    );
  }
}