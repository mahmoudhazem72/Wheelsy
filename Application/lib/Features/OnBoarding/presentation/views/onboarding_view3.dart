import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/core/constants/app_constants.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/widgets/custom_button.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/widgets/animated_logo_container.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/widgets/description_title.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/widgets/onboarding_title.dart';

import '../widgets/modern_progress_indicator.dart';

class OnboardingView3 extends StatelessWidget {
  const OnboardingView3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.kWhite,
          ),
          child: Column(
            children: [
              // Main content area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Animated logo container
                      const AnimatedLogoContainer(
                        logoPath: AppConstants.onboarding3LogoPath,
                      ),
                      const SizedBox(height: 50),

                      // Title
                      const OnBoardingTitle(titleText: "Secure Connection"),
                      const SizedBox(height: 20),

                      // Description
                      const DescriptionTitle(
                        descriptionText:
                            "Connect patients and caregivers securely through QR code pairing",
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom section
              Container(
                margin: const EdgeInsets.only(bottom: 40),
                child: Column(
                  children: [
                    // Progress indicator - index 2 (third dot active)
                    const ModernProgressIndicator(currentIndex: 2),
                    const SizedBox(height: 30),

                    // Navigation buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          // Back button
                          Expanded(
                            child: CustomButton(
                              buttonText: "Back",
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              backgroundColor: AppColors.kMediumGrey,
                              foregroundColor: AppColors.kWhite,
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Get Started button
                          Expanded(
                            child: CustomButton(
                              buttonText: "Started",
                              onPressed: () {
                                context.go('/patient-home');
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}