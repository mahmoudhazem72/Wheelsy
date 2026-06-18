import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/constants/app_constants.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/features/Splash/presentation/widgets/animated_title.dart';
import 'package:wheelsy_version1_app/features/Splash/presentation/widgets/loading_indicator.dart';

class AnimatedLogo extends StatelessWidget {
  const AnimatedLogo({
    super.key,
    required Animation<double> fadeAnimation,
    required Animation<double> pulseAnimation,
  }) : _fadeAnimation = fadeAnimation, _pulseAnimation = pulseAnimation;

  final Animation<double> _fadeAnimation;
  final Animation<double> _pulseAnimation;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pulsing logo with shine
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.kWhite.withOpacity(0.95),
                          AppColors.kWhite.withOpacity(0.7),
                        ],
                      ),
                      // boxShadow: [
                      //   // BoxShadow(
                      //   //   color: AppColors.kBlack.withValues(
                      //   //    alpha:  0.4,
                      //   //   ),
                      //   //   blurRadius: 40,
                      //   //   spreadRadius: 8,
                      //   // ),
                      //   // // BoxShadow(
                      //   //   color: AppColors.kBlack.withValues(alpha: 0.2),
                      //   //   blurRadius: 60,
                      //   //   offset: const Offset(0, -10),
                      //   // ),
                      // ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        AppConstants.splashLogoPath,
                        height: 120,
                        width: 120,
                        fit: BoxFit.contain,
                        color: AppColors.secondaryColor1,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ),
                  ),
                );
              },
            ),
    
            const SizedBox(height: 48),
    
            // Animated title with shimmer (brighter contrast on dark bg)
            AnimatedTitle(),
    
            const SizedBox(height: 12),
    
            // Subtitle
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                "Smart Wheelchair Assistant",
                style: AppStyles.styleW500White20(context),
              ),
            ),
    
            const SizedBox(height: 80),
    
            // Loading indicator (darker stroke for contrast)
            LoadingIndicator(fadeAnimation: _fadeAnimation),
          ],
        ),
      ),
    );
  }
}



