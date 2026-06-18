import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/themes/app_styles.dart';

class HeaderInfo extends StatefulWidget {
  const HeaderInfo({super.key});

  @override
  State<HeaderInfo> createState() => _HeaderInfoState();
}

class _HeaderInfoState extends State<HeaderInfo> {
  String _caregiverName = '';

  @override
  void initState() {
    super.initState();
    _loadCaregiverName();
  }

  Future<void> _loadCaregiverName() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (mounted) {
      setState(() {
        _caregiverName = doc.data()?['name'] ?? 'Caregiver';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Welcome!", style: AppStyles.styleW800Navy32(context)),
        Text(
          _caregiverName.isEmpty ? '...' : _caregiverName,
          style: AppStyles.styleNormalMediumDarkGray16(context).copyWith(
            fontSize: 20 , fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
