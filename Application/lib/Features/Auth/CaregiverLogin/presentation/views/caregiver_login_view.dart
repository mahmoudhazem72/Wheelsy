import 'package:flutter/material.dart';

import '../widgets/caregiver_login_view_body.dart';


class CaregiverLoginView extends StatelessWidget {
   CaregiverLoginView({super.key});
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return CaregiverLoginViewBody(emailController: emailController, passwordController: passwordController);
  }
}

