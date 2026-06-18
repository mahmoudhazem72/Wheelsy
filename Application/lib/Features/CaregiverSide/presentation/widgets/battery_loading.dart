import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class BatteryLoading extends StatelessWidget {
  const BatteryLoading({
    super.key,
    required this.batteryLevel,
  });

  final int batteryLevel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: AppColors.kLightGrey,
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: batteryLevel / 100,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondaryColor2,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

