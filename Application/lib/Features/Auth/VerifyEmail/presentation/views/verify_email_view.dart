import 'package:flutter/material.dart';


import '../widgets/verify_email_view_body.dart';

class VerifyEmailView extends StatelessWidget {
  const VerifyEmailView({super.key});

  @override
  Widget build(BuildContext context) {
     return Scaffold(
      body: VerifyEmailViewBody(),
    );
  }
}
