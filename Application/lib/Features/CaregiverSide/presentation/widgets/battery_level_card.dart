import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/battery_icon_with_text.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/styled_card.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

import 'battery_loading.dart';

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

