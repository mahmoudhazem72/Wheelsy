import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

abstract class AppStyles {
  AppStyles._();
  static TextStyle styleBold28(BuildContext context, Color textColor) {
    return TextStyle(
      color: textColor,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    );
  }

  static TextStyle styleNormal20(BuildContext context , Color textColor) {
    return TextStyle(color: textColor, fontSize: 20);
  }

  static TextStyle styleNormal16(BuildContext context, Color textColor) {
    return TextStyle(fontSize: 16, color: textColor);
  }

  //? For Onboarding Screens
  static TextStyle styleW400Gray18(BuildContext context) {
    return TextStyle(
      color: AppColors.kGrey,
      fontSize: 18,
      height: 1.5,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle styleW60018(BuildContext context , Color textColor) {
    return TextStyle(
      color: textColor,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );
  }
  static TextStyle styleBoldNavy32(BuildContext context) {
    return TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      height: 1.3,
      color: AppColors.secondaryColor1,
    );
  }

  //

  static TextStyle styleW600Navy17(BuildContext context) {
    return TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: Color(0xFF2F4858),
    );
  }

  static TextStyle styleNormalLightBlack14(BuildContext context) {
    return TextStyle(fontSize: 14, color: AppColors.kLightBlack);
  }

  static TextStyle styleNormalLightGray14(BuildContext context) {
    return TextStyle(fontSize: 14, color: AppColors.kLightGrey);
  }

  static TextStyle styleW600MediumDarkNavy14(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Color(0xFF2F4858),
    );
  }

  static TextStyle styleW800Navy32(BuildContext context) {
    return TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: Color(0xFF2F4858),
    );
  }

 //? For Verify Email Screen
  static TextStyle styleW500GrayBlue16(BuildContext context) {
    return TextStyle(fontSize: 16, color: AppColors.fifthColor , fontWeight: FontWeight.w500);
  }

  static TextStyle styleNormalDarkNavy13(BuildContext context) {
    return TextStyle(fontSize: 13, color: AppColors.secondaryColor2);
  }

  static TextStyle style12W600(BuildContext context) {
    return TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Color(0xFF2F4858),
    );
  }

  static TextStyle styleW700MediumDarkNavy16(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.secondaryColorLighter,
    );
  }

    static TextStyle styleNormalMediumDarkGray16(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      color: AppColors.kMediumGrey,
    );
  }

  //? For Splash Screen

  static TextStyle styleW500White20(BuildContext context) {
    return TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w500,
      color: AppColors.kWhite,
      letterSpacing: 1.2,
    );
  }

  static TextStyle styleW900WhiteWithShadow48(BuildContext context) {
    return TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.w900,
      color: Colors.white,
      letterSpacing: 2,
      shadows: [
        Shadow(color: Colors.black38, offset: Offset(2, 2), blurRadius: 6),
      ],
    );
  }
}
