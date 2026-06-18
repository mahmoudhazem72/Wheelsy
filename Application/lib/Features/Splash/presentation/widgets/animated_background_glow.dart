import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

class AnimatedBackgroundGlow extends StatelessWidget {
  const AnimatedBackgroundGlow({
    super.key,
    required AnimationController pulseController,
    required this.size,
  }) : _pulseController = pulseController;

  final AnimationController _pulseController;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Positioned(
          top: size.height * 0.2,
          left: size.width * 0.5 - 150,
          child: Opacity(
            opacity: 0.2 + (_pulseController.value * 0.15),
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondaryColor1.withOpacity(0.3),
                    blurRadius: 80,
                    spreadRadius: _pulseController.value * 30,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
