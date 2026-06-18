import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_home_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_home_state.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/Core/services/ble_service.dart';

import '../../../../Core/routing/app_routes.dart';

class PatientHeader extends StatelessWidget {
  const PatientHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PatientHomeCubit, PatientHomeState>(
      builder: (context, homeState) {
        String userName = 'Loading...';
        if (homeState is PatientHomeLoaded) {
          userName = homeState.patientName;
        } else if (homeState is PatientHomeError) {
          userName = 'Error';
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Left: title + username + BLE badge stacked vertically
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient View',
                      style: AppStyles.styleW60018(
                        context,
                        AppColors.kWhite,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      userName,
                      style: AppStyles.styleW600MediumDarkNavy14(context)
                          .copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.kMediumGrey,
                          ),
                    ),
                    const SizedBox(height: 6),
                    // BLE Status indicator — compact pill under title
                    StreamBuilder<bool>(
                      stream: BleService().connectionStream,
                      initialData: BleService().isConnected,
                      builder: (context, snapshot) {
                        final isConnected = snapshot.data ?? false;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Pulsing dot
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isConnected ? Colors.greenAccent : Colors.orangeAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isConnected ? 'ESP32 Connected' : 'Scanning for ESP32...',
                              style: TextStyle(
                                color: isConnected ? Colors.greenAccent : Colors.orangeAccent,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Right: action buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeaderIconButton(
                    icon: Icons.notifications,
                    color: AppColors.forthColor,
                    onTap: () => context.go(AppRoutes.patientNotifications),
                  ),
                  const SizedBox(width: 8),
                  _HeaderTextButton(
                    label: 'Caregivers',
                    onTap: () {
                      final cubit = context.read<PatientHomeCubit>();
                      context.push(AppRoutes.allCaregivers, extra: cubit);
                    },
                  ),
                  const SizedBox(width: 8),
                  _HeaderIconButton(
                    icon: Icons.logout,
                    color: AppColors.kRed,
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        context.go(AppRoutes.selectSide);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Small reusable icon button ───────────────────────────────────────────────
class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _HeaderIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.kPrimaryColor2,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

// ── Small reusable text button ───────────────────────────────────────────────
class _HeaderTextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _HeaderTextButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.kPrimaryColor2,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.forthColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
