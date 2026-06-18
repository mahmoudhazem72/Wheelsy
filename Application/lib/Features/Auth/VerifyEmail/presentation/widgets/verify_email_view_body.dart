import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/Core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/Features/Auth/VerifyEmail/presentation/widgets/code_numbers_place.dart';
import 'package:wheelsy_version1_app/core/widgets/custom_button.dart';

import 'email_icon.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VerifyEmailViewBody extends StatelessWidget {
  const VerifyEmailViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String email = '';
        String role = '';
        if (state is AuthSuccess) {
          email = state.user.email;
          role = state.user.role;
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.kPrimaryColor2, AppColors.kWhite],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Email Icon
                  EmailIcon(),
                  const SizedBox(height: 40),
                  // Title
                  Text(
                    'Verify Email',
                    style: AppStyles.styleBoldNavy32(context).copyWith(fontSize: 28),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  // Description
                  Text(
                    'A verification link has been sent to your email address. Please check your inbox and click the link to verify your account.',
                    style: AppStyles.styleW400Gray18(context).copyWith(color: AppColors.kMediumGrey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Link sent to",
                    style: AppStyles.styleW400Gray18(context).copyWith(color: AppColors.kMediumGrey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    email.isNotEmpty ? email : 'your email',
                    style: AppStyles.styleW400Gray18(context).copyWith(color: AppColors.secondaryColor1),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  // Verify Button
                  CustomButton(
                    buttonText: "I have verified",
                    onPressed: () async {
                      // Show loading indicator or directly await
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await user.reload();
                        final refreshedUser = FirebaseAuth.instance.currentUser;
                        
                        if (refreshedUser != null && refreshedUser.emailVerified) {
                          String currentRole = role;
                          
                          // If the state was lost (e.g., app restarted), fetch from Firestore directly
                          if (currentRole.isEmpty) {
                            try {
                              final doc = await FirebaseFirestore.instance.collection('users').doc(refreshedUser.uid).get();
                              if (doc.exists) {
                                currentRole = doc.data()?['role'] ?? '';
                              }
                            } catch (e) {
                              // Ignore and optionally log
                            }
                          }

                          if (context.mounted) {
                            if (currentRole == 'patient') {
                              context.go(AppRoutes.patientHome);
                            } else if (currentRole == 'caregiver') {
                              context.go(AppRoutes.caregiverHome); // Caregiver goes to caregiver home or otp entry
                            } else {
                              context.go(AppRoutes.selectSide);
                            }
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Email not verified yet. Please check your inbox.')),
                            );
                          }
                        }
                      }
                    },
                    backgroundColor: AppColors.secondaryColor1,
                  ),
                  const SizedBox(height: 16),
                  // Resend Code
                  TextButton(
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null && !user.emailVerified) {
                        await user.sendEmailVerification();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Verification link resent.')),
                        );
                      }
                    },
                    child: Text(
                      'Resend Link',
                      style: AppStyles.styleW500GrayBlue16(context),
                    ),
                  ),
                  // Use Different Email
                  TextButton(
                    onPressed: () {
                      context.go(AppRoutes.selectSide);
                    },
                    child: Text(
                      'Return Home',
                      style: AppStyles.styleW500GrayBlue16(context),
                    ),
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
