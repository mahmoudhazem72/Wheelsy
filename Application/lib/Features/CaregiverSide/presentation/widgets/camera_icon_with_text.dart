import 'package:flutter/material.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/themes/app_styles.dart';
import 'camera_icon.dart';

class CameraIconWithText extends StatelessWidget {
  const CameraIconWithText({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CameraIcon(),
        const SizedBox(width: 16),
         Text(
          "Camera Access",
          style:AppStyles.styleW600Navy17(context).copyWith(color: AppColors.secondaryColor2),
        ),
      ],
    );
  }
}

