import 'package:flutter/material.dart';

class RoleSideContent extends StatelessWidget {
  const RoleSideContent({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.titleStyle,
    required this.subtitle,
    required this.subTitleColor,
    required this.arrowIconColor,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final TextStyle? titleStyle;
  final String subtitle;
  final Color? subTitleColor;
  final Color? arrowIconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 30),
    
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: titleStyle),
            Text(subtitle, style: TextStyle(color: subTitleColor)),
          ],
        ),
    
        Spacer(),
    
        Icon(Icons.arrow_forward_ios, color: arrowIconColor, size: 30),
      ],
    );
  }
}
