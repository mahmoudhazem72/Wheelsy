import 'package:flutter/material.dart';

import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/themes/app_styles.dart';
import 'camera_icon_with_text.dart';
import 'request_camera_access_button.dart';
import 'styled_card.dart';

class CameraAccessCard extends StatelessWidget {
  final String lastRequest;
  const CameraAccessCard({super.key, required this.lastRequest});

  @override
  Widget build(BuildContext context) {
    return StyledCard(
      color: AppColors.kWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CameraIconWithText(),
          const SizedBox(height: 16),
          RequestCameraAccessButton(),
          const SizedBox(height: 12),
          Text(
            "patient will receive a notification to access or decline",
            style: AppStyles.styleNormalLightGray14(context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
