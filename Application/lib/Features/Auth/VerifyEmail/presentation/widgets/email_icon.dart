import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/themes/app_colors.dart';

class EmailIcon extends StatelessWidget {
  const EmailIcon({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.kLightBlack.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Icon(
        Icons.mark_email_unread_outlined,
        size: 50,
        color: Color(0xFF3E5879),
      ),
    );
  }
}
