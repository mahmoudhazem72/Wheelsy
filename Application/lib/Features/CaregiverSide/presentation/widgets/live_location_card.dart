import 'package:flutter/material.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/themes/app_styles.dart';
import 'address_icon_with_text.dart';
import 'location_or_accuracy_info.dart';
import 'styled_card.dart';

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
