import 'package:flutter/material.dart';

import '../../../../Core/themes/app_colors.dart';

class AlertTitle extends StatelessWidget {
  const AlertTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Status chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.kEmergencyRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.kEmergencyRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'Alert Sent',
                style: TextStyle(
                  color: AppColors.kEmergencyRed,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Sending Emergency\nAlert',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.kEmergencyTextPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 28,
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}