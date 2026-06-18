import 'package:flutter/material.dart';

import '../widgets/patient_notifications_view_body.dart';

class PatientNotificationsView extends StatelessWidget {
  const PatientNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: PatientNotificationsViewBody());
  }
}
