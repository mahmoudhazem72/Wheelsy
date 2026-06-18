import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class LocationOrAccuracyInfo extends StatelessWidget {
  const LocationOrAccuracyInfo({
    super.key,
    required this.text,
    required this.indoorLocationOrAccuracy,
  });

  final String text;
  final String indoorLocationOrAccuracy;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(text, style: AppStyles.styleNormalLightGray14(context)),
        Text(
          indoorLocationOrAccuracy,
          style: AppStyles.styleW600MediumDarkNavy14(context),
        ),
      ],
    );
  }
}
