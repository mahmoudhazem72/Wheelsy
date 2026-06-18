import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Core/widgets/custom_gender_dropdown.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/core/widgets/custom_button.dart';
import 'package:wheelsy_version1_app/core/widgets/unified_input_field.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_event.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_state.dart';

class CaregiverRegisterViewBody extends StatefulWidget {
  const CaregiverRegisterViewBody({super.key});

  @override
  State<CaregiverRegisterViewBody> createState() =>
      _CaregiverRegisterViewBodyState();
}

class _CaregiverRegisterViewBodyState extends State<CaregiverRegisterViewBody> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  String? selectedGender;

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          context.go(AppRoutes.verifyEmail);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Container(
          height: MediaQuery.of(context).size.height,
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
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
                    Text(
                      "Welcome!",
                      style: AppStyles.styleBold28(
                        context,
                        AppColors.secondaryColor1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Let's Set Up Your Profile",
                      style: AppStyles.styleNormal16(
                        context,
                        AppColors.kMediumGrey,
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Form Fields
                    UnifiedInputField(
                      controller: nameController,
                      icon: Icons.person_outline,
                      hint: "Full Name",
                      keyboardType: TextInputType.name,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 10),
                    UnifiedInputField(
                      controller: ageController,
                      icon: Icons.person_outline,
                      hint: "Age",
                      keyboardType: TextInputType.number,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 10),
                    CustomGenderDropDown(
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    UnifiedInputField(
                      controller: emailController,
                      icon: Icons.email_outlined,
                      hint: "Email Address",
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 10),
                    UnifiedInputField(
                      controller: passwordController,
                      icon: Icons.lock_outline,
                      hint: "Password",
                      obscureText: true,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 10),
                    UnifiedInputField(
                      controller: confirmPasswordController,
                      icon: Icons.lock_outline,
                      hint: "Confirm Password",
                      obscureText: true,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 20),
                    if (state is AuthLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.secondaryColor1,
                        ),
                      )
                    else
                      CustomButton(
                        buttonText: 'Register',
                        onPressed: () {
                          if (passwordController.text !=
                              confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Passwords do not match'),
                              ),
                            );
                            return;
                          }
                          if (emailController.text.isNotEmpty &&
                              passwordController.text.isNotEmpty) {
                            context.read<AuthBloc>().add(
                              CaregiverRegisterRequested(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                name: nameController.text.trim().isNotEmpty
                                    ? nameController.text.trim()
                                    : null,
                                age: ageController.text.trim().isNotEmpty
                                    ? ageController.text.trim()
                                    : null,
                                gender: selectedGender,
                              ),
                            );
                          }
                        },
                        backgroundColor: AppColors.secondaryColor1,
                      ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account?",
                          style: AppStyles.styleW400Gray18(
                            context,
                          ).copyWith(fontSize: 16),
                        ),
                        TextButton(
                          onPressed: () {
                            context.go(AppRoutes.caregiverLogin);
                          },
                          child: Text(
                            'Login',
                            style: AppStyles.styleW500GrayBlue16(
                              context,
                            ).copyWith(color: AppColors.secondaryColor1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
