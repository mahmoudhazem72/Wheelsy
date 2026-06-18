import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_home_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_home_state.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/widgets/caregiver_card.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class AllCaregiverViewBody extends StatelessWidget {
  const AllCaregiverViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.go(AppRoutes.patientHome),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.secondaryColor1,
            size: 24,
          ),
        ),
        title: Text(
          'All Caregivers',
          style: AppStyles.styleBoldNavy32(context).copyWith(fontSize: 28),
        ),
        centerTitle: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.kPrimaryColor2, AppColors.kWhite],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30), // Space for AppBar
              // Caregivers List
              Expanded(
                child: BlocBuilder<PatientHomeCubit, PatientHomeState>(
                  builder: (context, state) {
                    if (state is PatientHomeLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.secondaryColor1),
                      );
                    } else if (state is PatientHomeError) {
                      return Center(
                        child: Text(
                          state.message,
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    } else if (state is PatientHomeLoaded) {
                      final caregivers = state.caregivers;
                      
                      if (caregivers.isEmpty) {
                        return Center(
                          child: Text(
                            'No caregivers linked yet.',
                            style: AppStyles.styleW600MediumDarkNavy14(context),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: caregivers.length,
                        itemBuilder: (context, index) {
                          final caregiver = caregivers[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: CaregiverCard(
                              name: caregiver.name,
                              ageGender: '${caregiver.age} years • ${caregiver.gender}',
                              isActive: index % 3 != 0, // Demo active/inactive
                              onLeave: () {
                                // Show leave confirmation
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Leave Caregiver?'),
                                    content: const Text(
                                      'You will not be linked to this caregiver anymore, and they will not be able to link with you again.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => ctx.pop(),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          ctx.pop();
                                          context.read<PatientHomeCubit>().unlinkCaregiver(caregiver.uid);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Unlinked from ${caregiver.name}'),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Leave',
                                          style: TextStyle(color: AppColors.kRed),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

