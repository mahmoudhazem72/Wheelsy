import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    this.backgroundColor,
    this.foregroundColor,
    required this.buttonText,
    this.buttonTextStyle,
    this.onPressed,
    this.width,
  });
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String buttonText;
  final TextStyle? buttonTextStyle;
  final void Function()? onPressed;
  final double? width;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: width ?? double.infinity,
        height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? AppColors.secondaryColor1,
            foregroundColor: foregroundColor ?? Colors.white,
            elevation: 4,
            shadowColor: AppColors.secondaryColorLighter.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onPressed,
          child: Text(buttonText, style: buttonTextStyle),
        ),
      ),
    );
  }
}
