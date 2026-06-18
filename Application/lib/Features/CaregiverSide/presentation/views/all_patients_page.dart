import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_cubit.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/patient_card.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/widgets/patients_count.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

import '../../cubit/all_patients_cubit/all_patients_cubit.dart';
import '../../cubit/all_patients_cubit/all_patients_state.dart';
import '../widgets/add_patient_button.dart';

class AllPatientsPage extends StatelessWidget {
  final CaregiverDashboardCubit? dashboardCubit;
  const AllPatientsPage({super.key, this.dashboardCubit});

  @override
  Widget build(BuildContext context) {
    final providers = <BlocProvider>[
      BlocProvider<AllPatientsCubit>(create: (_) => AllPatientsCubit()),
    ];
    if (dashboardCubit != null) {
      providers.add(
        BlocProvider<CaregiverDashboardCubit>.value(value: dashboardCubit!),
      );
    }

    return MultiBlocProvider(
      providers: providers,
      child: const _AllPatientsView(),
    );
  }
}

class _AllPatientsView extends StatelessWidget {
  const _AllPatientsView();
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
                  children: [
                    // Back Button
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.secondaryColorLighter,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Title
                    Text(
                      "All Patients",
                      style: AppStyles.styleBold28(
                        context,
                        AppColors.secondaryColorLighter,
                      ).copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    // Add Patient Button
                    AddPatientButton(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Patients Count
              PatientsCount(),
              const SizedBox(height: 24),
              // Patient Cards
              Expanded(
                child: BlocBuilder<AllPatientsCubit, AllPatientsState>(
                  builder: (context, state) {
                    if (state is AllPatientsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.secondaryColorLighter
                        ),
                      );
                    }

                    if (state is AllPatientsLoaded) {
                      if (state.patients.isEmpty) {
                        return  Center(
                          child: Text(
                            "No patients yet",
                            style: AppStyles.styleNormal16(context, AppColors.kLightGrey),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: state.patients.length,
                        itemBuilder: (context, index) {
                          final patient = state.patients[index];
                          return PatientCard(patient: patient);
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
