import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class CaregiverAvatarWithIndicator extends StatelessWidget {
  const CaregiverAvatarWithIndicator({
    super.key,
    required this.isActive,
  });

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.secondaryColor1.withOpacity(0.2),
          child: CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.secondaryColor1,
            child: const Icon(
              Icons.person,
              color: AppColors.kWhite,
              size: 32,
            ),
          ),
        ),
        if (isActive)
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.kGreen,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.kWhite, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
