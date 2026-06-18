import 'package:flutter/material.dart';
import '../widgets/patient_login_view_body.dart';

class PatientLoginView extends StatelessWidget {
  PatientLoginView({super.key});
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return PatientLoginViewBody(emailController: emailController, passwordController: passwordController);
  }
}

