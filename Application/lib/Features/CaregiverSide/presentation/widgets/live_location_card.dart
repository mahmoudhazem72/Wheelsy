import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/address_icon_with_text.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/styled_card.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

import 'location_or_accuracy_info.dart';

class LiveLocationCard extends StatelessWidget {
  final String address;
  final String indoorLocation;
  final int accuracy;

  const LiveLocationCard({
    super.key,
    required this.address,
    required this.indoorLocation,
    required this.accuracy,
  });

  @override
  Widget build(BuildContext context) {
    return StyledCard(
      color: AppColors.kWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AddressIconWithText(),
          const SizedBox(height: 8),
          Text(address, style: AppStyles.styleNormalLightGray14(context)),
          const SizedBox(height: 12),
          LocationOrAccuracyInfo(
            text: "Indoor Location",
            indoorLocationOrAccuracy: indoorLocation,
          ),
          const SizedBox(height: 8),
          LocationOrAccuracyInfo(
            text: "Accuracy",
            indoorLocationOrAccuracy: "$accuracy meters",
          ),
        ],
      ),
    );
  }
}
