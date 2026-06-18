import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class ActiveIcon extends StatelessWidget {
  const ActiveIcon({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.forthColor,
        borderRadius: BorderRadius.circular(20),
      ),

      //! we need check here about size of text to use text style
      child: const Text(
        "Active",
        style: TextStyle(
          color: AppColors.secondaryColor2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}


