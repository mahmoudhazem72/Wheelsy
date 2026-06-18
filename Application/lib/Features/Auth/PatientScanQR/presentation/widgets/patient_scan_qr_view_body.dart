import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/core/widgets/custom_button.dart';
import 'package:wheelsy_version1_app/Features/Auth/PatientScanQR/presentation/widgets/camera_scanner.dart';
import 'package:wheelsy_version1_app/core/widgets/or_line_divider.dart';

class PatientScanQrViewBody extends StatelessWidget {
  const PatientScanQrViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.kPrimaryColor2, AppColors.kWhite],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Scan Your QR Code",
                style: AppStyles.styleBold28(
                  context,
                  AppColors.secondaryColor1,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                "Point your camera at the QR code on your wheelchair",
                textAlign: TextAlign.center,
                style: AppStyles.styleNormal16(context, AppColors.kMediumGrey),
              ),
              const SizedBox(height: 40),
              CameraScanner(),

              const SizedBox(height: 40),
              ORLineDivider(),
              const SizedBox(height: 10),
              CustomButton(
                buttonText: 'Login with Gmail',
                onPressed: () {
                  context.go(AppRoutes.patientLogin);
                },
                backgroundColor: AppColors.secondaryColor1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
