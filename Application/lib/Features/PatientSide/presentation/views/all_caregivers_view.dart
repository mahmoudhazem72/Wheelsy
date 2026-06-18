import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/patient_home_cubit.dart';
import '../widgets/all_caregiver_view_body.dart';

class AllCaregiversView extends StatelessWidget {
  final PatientHomeCubit? homeCubit;

  const AllCaregiversView({super.key, this.homeCubit});

  @override
  Widget build(BuildContext context) {
    // If cubit is not provided from extra, fallback to creating a new one (though expected to be passed)
    return BlocProvider.value(
      value: homeCubit ?? PatientHomeCubit(),
      child: Scaffold(
        body: const AllCaregiverViewBody(),
      ),
    );
  }
}