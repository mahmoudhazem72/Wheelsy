import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/features/SelectSide/presentation/widgets/role_side_content.dart';

class RoleSideContainer extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? boxDecorationColor;
  final Color borderColor;
  final Color? iconColor;
  final TextStyle? titleStyle;
  final Color? subTitleColor;
  final Color? arrowIconColor;
  const RoleSideContainer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.boxDecorationColor,
    required this.borderColor,
    required this.iconColor,
    required this.titleStyle,
    required this.subTitleColor,
    required this.arrowIconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: boxDecorationColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.kBlack.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        // ---------- Option Content ----------
        child: RoleSideContent(icon: icon, iconColor: iconColor, title: title, titleStyle: titleStyle, subtitle: subtitle, subTitleColor: subTitleColor, arrowIconColor: arrowIconColor),
      ),
    );
  }
}

