import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/Auth/PatientRegister/presentation/widgets/patient_register_view_body.dart';

class PatientRegisterView extends StatelessWidget {
  final String? otp;
  
  const PatientRegisterView({super.key, this.otp});

  @override
  Widget build(BuildContext context) {
    return PatientRegisterViewBody(otp: otp);
  }
}

