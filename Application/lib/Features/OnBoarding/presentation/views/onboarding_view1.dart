import 'package:flutter/material.dart';
import '../../../../Core/constants/app_constants.dart';
import '../../../../Core/themes/app_colors.dart';
import '../../../../Core/widgets/custom_button.dart';
import '../widgets/animated_logo_container.dart';
import '../widgets/description_title.dart';
import '../widgets/modern_progress_indicator.dart';
import '../widgets/onboarding_title.dart';
import 'onboarding_view2.dart';

class OnboardingView1 extends StatelessWidget {
  const OnboardingView1({super.key});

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
                      AnimatedLogoContainer(
                        logoPath: AppConstants.onboarding1LogoPath,
                      ),
                      const SizedBox(height: 50),

                      // Gradient title
                      OnBoardingTitle(titleText: "Welcome to Wheelsy"),
                      const SizedBox(height: 20),

                      // Description
                      DescriptionTitle(
                        descriptionText:
                            "Your Smart Wheelchair companion for enhanced mobility and care",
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
                    // Progress indicator - index 0 (first dot active)
                    const ModernProgressIndicator(currentIndex: 0),
                    const SizedBox(height: 30),

                    // Next button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: CustomButton(
                        buttonText: "Next",
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OnboardingView2(),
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
      ),
    );
  }
}