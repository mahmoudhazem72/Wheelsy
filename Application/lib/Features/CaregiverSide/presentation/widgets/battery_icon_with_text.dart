import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

import 'battery_icon.dart';

class BatteryIconWithText extends StatelessWidget {
  const BatteryIconWithText({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BatteryIcon(),
        const SizedBox(width: 16),
         Text(
          "Battery Level",
          style: AppStyles.styleW600Navy17(context).copyWith(color: AppColors.secondaryColor2),
        ),
      ],
    );
  }
}

