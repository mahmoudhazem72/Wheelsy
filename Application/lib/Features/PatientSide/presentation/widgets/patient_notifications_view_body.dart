
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class PatientNotificationsViewBody extends StatelessWidget {
  const PatientNotificationsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.kPrimaryColor2, AppColors.kWhite],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.go(AppRoutes.patientHome),
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.secondaryColor1,
                      size: 20,
                    ),
                  ),

                  Text(
                    'Notifications',
                    style: AppStyles.styleBoldNavy32(
                      context,
                    ).copyWith(fontSize: 28),
                    // textAlign: TextAlign.center,
                  ),
                ],
              ),

              // Add more notification widgets here
              Spacer(flex: 1),
              Center(
                child: Icon(
                  Icons.inbox,
                  size: 200,
                  color: AppColors.forthColor,
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: Text(
                  'No Notifications, Wait For Caregiver',
                  style: AppStyles.styleW400Gray18(
                    context,
                  ).copyWith(color: AppColors.kMediumGrey),
                ),
              ),
              Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
