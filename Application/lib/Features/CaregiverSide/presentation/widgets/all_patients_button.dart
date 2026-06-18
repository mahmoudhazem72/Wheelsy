import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_cubit.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class AllPatientsButton extends StatelessWidget {
  const AllPatientsButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        final cubit = context.read<CaregiverDashboardCubit>();
        context.push(AppRoutes.allPatients, extra: cubit);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.kWhite,
        foregroundColor: AppColors.secondaryColor1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
      ),
      child: Text(
        "All patients",
        style: AppStyles.styleW600Navy17(context),
      ),
    );
  }
}