import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Features/SelectSide/presentation/widgets/select_side_view_body.dart';

class SelectSideView extends StatelessWidget {
  SelectSideView({super.key});
  String selectedRole = '';

  @override
  Widget build(BuildContext context) {
    return SelectSideViewBody(selectedRole: selectedRole);
  }
}

