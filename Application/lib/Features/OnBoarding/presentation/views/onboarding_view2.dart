import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/constants/app_constants.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/widgets/custom_button.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/views/onboarding_view3.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/widgets/animated_logo_container.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/widgets/description_title.dart';
import 'package:wheelsy_version1_app/features/OnBoarding/presentation/widgets/onboarding_title.dart';

import '../widgets/modern_progress_indicator.dart';

class OnboardingView2 extends StatelessWidget {
  const OnboardingView2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(color: AppColors.kWhite),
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
                        logoPath: AppConstants.onboarding2LogoPath,
                      ),
                      const SizedBox(height: 50),

                      // Title
                      const OnBoardingTitle(titleText: "Patient Care"),
                      const SizedBox(height: 20),

                      // Description
                      const DescriptionTitle(
                        descriptionText:
                            "Monitor and manage patient information with ease and security",
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom section - now correctly wrapped in Container like views 1 and 3
              Container(
                margin: const EdgeInsets.only(bottom: 40),
                child: Column(
                  children: [
                    // Progress indicator - index 1 (second dot active)
                    const ModernProgressIndicator(currentIndex: 1),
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

                          // Next button
                          Expanded(
                            child: CustomButton(
                              buttonText: "Next",
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const OnboardingView3(),
                                  ),
                                );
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