import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/Core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/Core/widgets/custom_button.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_event.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_state.dart';

class OtpEntryViewBody extends StatefulWidget {
  const OtpEntryViewBody({super.key});

  @override
  State<OtpEntryViewBody> createState() => _OtpEntryViewBodyState();
}

class _OtpEntryViewBodyState extends State<OtpEntryViewBody> {
  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLinkSuccess) {
          context.go(AppRoutes.caregiverHome);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.kPrimaryColor2, AppColors.kWhite],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 150.0),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 60),
                      Text(
                        "Enter OTP Code",
                        style: AppStyles.styleBoldNavy32(context).copyWith(fontSize: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "This code is engraved on your patient's wheelchair below the QR code",
                        style: AppStyles.styleW400Gray18(context)
                            .copyWith(color: AppColors.kMediumGrey),
                      ),
                      const SizedBox(height: 40),
                      // OTP Input Field
                      Center(
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 400),
                          decoration: BoxDecoration(
                            color: AppColors.forthColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.kLightBlack.withOpacity(0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _otpController,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.kLightBlack,
                              letterSpacing: 2.0,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 20),
                              hintText: "WC_123",
                              hintStyle: AppStyles.styleW60018(context, AppColors.kLightGrey),
                            ),
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.done,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      if (state is AuthLoading)
                        const Center(
                          child: CircularProgressIndicator(color: AppColors.secondaryColor1),
                        )
                      else
                        CustomButton(
                          buttonText: 'Link Patient',
                          onPressed: () {
                            final otp = _otpController.text.trim();
                            if (otp.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter the OTP code.')),
                              );
                              return;
                            }
                            context.read<AuthBloc>().add(
                              CaregiverLinkPatientRequested(otp: otp),
                            );
                          },
                          backgroundColor: AppColors.secondaryColor1,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
