import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';
import 'package:wheelsy_version1_app/Features/SelectSide/presentation/widgets/side_container.dart';

class SelectSideViewBody extends StatelessWidget {
  const SelectSideViewBody({
    super.key,
    required this.selectedRole,
  });

  final String selectedRole;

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
    
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Welcome!",
                  style: AppStyles.styleBold28(
                    context,
                    AppColors.secondaryColor1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Please select your role to continue",
                  style: AppStyles.styleNormal16(context , AppColors.kMediumGrey),
                ),
                const SizedBox(height: 40),
                RoleSideContainer(
                  title: "I'm a Patient",
                  subtitle: "Receiving care",
                  icon: Icons.person_outline,
                  isSelected: selectedRole == 'patient',
                  arrowIconColor: AppColors.secondaryColor2,
                  borderColor: AppColors.secondaryColorLighter,
                  boxDecorationColor: AppColors.secondaryColor1,
                  iconColor: AppColors.secondaryColor2,
                  subTitleColor: AppColors.forthColor,
                  titleStyle: AppStyles.styleNormal16(
                    context,
                    AppColors.kWhite
                  ).copyWith(fontWeight: FontWeight.bold),
    
                  onTap: () {
                    context.go(AppRoutes.patientScanQR);
                  },
                ),
                const SizedBox(height: 20),
    
                RoleSideContainer(
                  title: "I'm a Caregiver",
                  subtitle: "Providing care",
                  icon: Icons.favorite_outline,
                  isSelected: selectedRole == 'caregiver',
                  arrowIconColor: AppColors.secondaryColor1,
                  borderColor: AppColors.transportColor,
                  boxDecorationColor: AppColors.secondaryColor2,
                  iconColor: AppColors.secondaryColor1,
                  subTitleColor: AppColors.kWhite,
                  titleStyle: AppStyles.styleNormal16(
                    context,
                    AppColors.kWhite
                  ).copyWith(fontWeight: FontWeight.bold),
                  onTap: () {
                    context.go(AppRoutes.caregiverRegistration);
                  },
                ),
    
                const SizedBox(height: 20),
                Text(
                  "You can always change this later in settings",
                  style: AppStyles.styleNormalLightBlack14(context),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
