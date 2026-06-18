import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/core/widgets/custom_button.dart';
import 'package:wheelsy_version1_app/core/widgets/or_line_divider.dart';
import 'package:wheelsy_version1_app/core/widgets/unified_input_field.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_event.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_state.dart';

class CaregiverLoginViewBody extends StatelessWidget {
  const CaregiverLoginViewBody({
    super.key,
    required this.emailController,
    required this.passwordController,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          if (state.user.role == 'caregiver') {
            context.go(AppRoutes.caregiverHome);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please login as a Patient.')),
            );
          }
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.kPrimaryColor2, AppColors.kWhite],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Caregiver Login",
                    style: AppStyles.styleBold28(
                      context,
                      AppColors.secondaryColor1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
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
                  const SizedBox(height: 30),
                  if (state is AuthLoading)
                    const CircularProgressIndicator(color: AppColors.secondaryColor1)
                  else
                    CustomButton(
                      buttonText: 'Login',
                      onPressed: () {
                        if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                          context.read<AuthBloc>().add(
                            LoginRequested(
                              email: emailController.text.trim(),
                              password: passwordController.text.trim(),
                            ),
                          );
                        }
                      },
                      backgroundColor: AppColors.secondaryColor1,
                    ),
                  const SizedBox(height: 10),
                  ORLineDivider(),
                  const SizedBox(height: 10),
                  CustomButton(
                    buttonText: 'Create an Account',
                    onPressed: () {
                      context.go(AppRoutes.caregiverRegistration);
                    },
                    backgroundColor: AppColors.secondaryColor2,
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
