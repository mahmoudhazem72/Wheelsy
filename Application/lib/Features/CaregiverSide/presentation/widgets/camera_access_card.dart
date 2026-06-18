import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/camera_icon_with_text.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/request_camera_access_button.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/styled_card.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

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
