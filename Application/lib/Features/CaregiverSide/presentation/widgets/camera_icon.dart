import 'package:flutter/material.dart';

import '../../../../Core/themes/app_colors.dart';

class CameraIcon extends StatelessWidget {
  const CameraIcon({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.forthColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.camera_alt_outlined,
        color: AppColors.secondaryColor2,
        size: 24,
      ),
    );
  }
}


