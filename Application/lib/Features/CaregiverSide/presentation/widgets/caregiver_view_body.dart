import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_cubit.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_state.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/battery_level_card.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/camera_access_card.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/live_location_card.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/patient_info_card.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';

import 'all_patients_button.dart';
import 'header_info.dart';

class CaregiverViewBody extends StatelessWidget {
  const CaregiverViewBody({super.key});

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    HeaderInfo(), 
                    Row(
                      children: [
                        AllPatientsButton(),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () async {
                            await FirebaseAuth.instance.signOut();
                            if (context.mounted) {
                              context.go(AppRoutes.selectSide);
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.kWhite,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.logout,
                                color: AppColors.kRed,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Patient Cards (Directly on Gradient)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child:
                      BlocBuilder<
                        CaregiverDashboardCubit,
                        CaregiverDashboardState
                      >(
                        builder: (context, state) {
                          if (state is CaregiverDashboardLoading) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppColors.secondaryColor2,
                              ),
                            );
                          }

                          if (state is CaregiverDashboardNoPatient) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.link_off, size: 64, color: AppColors.kLightGrey),
                                  const SizedBox(height: 16),
                                  Text(
                                    "No patient linked yet.",
                                    style: TextStyle(color: AppColors.kMediumGrey, fontSize: 18),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Please enter the patient's OTP to link.",
                                    style: TextStyle(color: AppColors.kLightGrey),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          }

                          if (state is CaregiverDashboardError) {
                            return Center(
                              child: Text(
                                state.message,
                                style: TextStyle(color: Colors.redAccent),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }

                          if (state is CaregiverDashboardLoaded) {
                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  // 1. Patient Info Card
                                  PatientInfoCard(state: state),
                                  const SizedBox(height: 20),

                                  // 2. Battery Level Card
                                  BatteryLevelCard(
                                    batteryLevel: state.batteryLevel,
                                  ),
                                  const SizedBox(height: 20),

                                  // 3. Live Location Card
                                  LiveLocationCard(
                                    address: state.address,
                                    indoorLocation: state.indoorLocation,
                                    accuracy: state.accuracy,
                                  ),
                                  const SizedBox(height: 20),

                                  // 4. Camera Access Card
                                  CameraAccessCard(
                                    lastRequest: state.lastCameraRequest,
                                  ),
                                  SizedBox(height: 20),
                                ],
                              ),
                            );
                          }

                          return Center(
                            child: Text(
                              "No data",
                              style: TextStyle(color: AppColors.kLightGrey),
                            ),
                          );
                        },
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
