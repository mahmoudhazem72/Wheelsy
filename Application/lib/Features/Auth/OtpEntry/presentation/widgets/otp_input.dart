import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/Core/themes/app_styles.dart';

class OtpInput extends StatelessWidget {
  const OtpInput({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color:AppColors.forthColor ,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.kLightBlack.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: TextEditingController(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.kLightBlack,
            letterSpacing: 2.0,
          ),
          decoration:  InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 20),
            hintText: "WC_123",
            hintStyle: AppStyles.styleW60018(context , AppColors.kLightGrey)
          ),
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }
}
