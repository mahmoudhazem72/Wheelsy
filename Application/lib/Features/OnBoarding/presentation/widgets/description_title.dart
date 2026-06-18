import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class DescriptionTitle extends StatelessWidget {
  const DescriptionTitle({super.key, required this.descriptionText});
  final String descriptionText;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Text(
        descriptionText,
        style: AppStyles.styleW400Gray18(context),
        textAlign: TextAlign.center,
      ),
    );
  }
}