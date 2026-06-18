import 'package:flutter/material.dart';

import '../themes/app_colors.dart';
import '../themes/app_styles.dart';


class ORLineDivider extends StatelessWidget {
  const ORLineDivider({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left Line
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(left: 40, right: 10),
            child: Divider(
              color: AppColors.secondaryColorLighter,
              thickness: 1,
            ),
          ),
        ),
    
        Text(
          "OR",
          style: AppStyles.styleNormal16(
            context,
            AppColors.secondaryColorLighter,
          ).copyWith(fontWeight: FontWeight.w500),
        ),
    
        // Right Line
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(left: 10, right: 40),
            child: Divider(
              color: AppColors.secondaryColorLighter,
              thickness: 1,
            ),
          ),
        ),
      ],
    );
  }
}

