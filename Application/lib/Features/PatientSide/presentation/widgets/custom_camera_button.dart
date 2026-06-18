import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class CustomCameraButton extends StatelessWidget {
  const CustomCameraButton({
    super.key,
    required this.icon,
    required this.text,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.kPrimaryColor2
                : AppColors.kCloseButtonColor,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: AppColors.forthColor, size: 30),
            onPressed: onTap,
          ),
        ),
        SizedBox(height: 8),
        Text(text, style: TextStyle(color: AppColors.kWhite, fontSize: 12)),
      ],
    );
  }
}
