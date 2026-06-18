
import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class OnBoardingTitle extends StatelessWidget {
  const OnBoardingTitle({super.key, required this.titleText});
  final String titleText;
  @override
  Widget build(BuildContext context) {
    return Text(
      titleText,
      style: AppStyles.styleBoldNavy32(context),
      textAlign: TextAlign.center,
    );
  }
}
