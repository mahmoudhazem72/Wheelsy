import 'package:flutter/material.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/themes/app_styles.dart';
import 'battery_icon_with_text.dart';
import 'battery_loading.dart';
import 'styled_card.dart';

class BatteryLevelCard extends StatelessWidget {
  final int batteryLevel;
  const BatteryLevelCard({super.key, required this.batteryLevel});

  @override
  Widget build(BuildContext context) {
    return StyledCard(
      color: AppColors.kWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BatteryIconWithText(),
          const SizedBox(height: 8),
          Text(
            "$batteryLevel% - Good",
            style: AppStyles.styleNormalLightGray14(context),
          ),
          const SizedBox(height: 12),
          BatteryLoading(batteryLevel: batteryLevel),
        ],
      ),
    );
  }
}

