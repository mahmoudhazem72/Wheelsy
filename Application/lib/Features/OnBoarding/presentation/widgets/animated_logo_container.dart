import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class AnimatedLogoContainer extends StatelessWidget {
  const AnimatedLogoContainer({super.key, required this.logoPath});
  final String logoPath;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.secondaryColor1, AppColors.kPrimaryColor1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.secondaryColorLighter.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Image.asset(logoPath, height: 120, color: AppColors.kWhite),
      ),
    );
  }
}