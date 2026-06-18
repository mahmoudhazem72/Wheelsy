// features/Caregiver/presentation/bloc/caregiver_dashboard_cubit.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Core/utiles/models/patient_model.dart';
import 'caregiver_dashboard_state.dart';

class CaregiverDashboardCubit extends Cubit<CaregiverDashboardState> {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CaregiverDashboardCubit({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        super(CaregiverDashboardInitial()) {
    loadPatientData();
  }

  Future<void> loadPatientData() async {
    emit(CaregiverDashboardLoading());
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        emit(CaregiverDashboardError('No logged in caregiver found.'));
        return;
      }

      // 1. Get the caregiver's document to find their linked patient
      final caregiverDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!caregiverDoc.exists) {
        emit(CaregiverDashboardError('Caregiver profile not found.'));
        return;
      }

      final linkedPatientId = caregiverDoc.data()?['linkedPatientId'] as String?
          ?? (caregiverDoc.data()?['linkedPatientIds'] as List<dynamic>?)?.first?.toString();

      if (linkedPatientId == null || linkedPatientId.isEmpty) {
        emit(CaregiverDashboardNoPatient());
        return;
      }

      // 2. Get the linked patient's document
      final patientDoc = await _firestore
          .collection('users')
          .doc(linkedPatientId)
          .get();

      if (!patientDoc.exists) {
        emit(CaregiverDashboardError('Linked patient not found.'));
        return;
      }

      final patientData = patientDoc.data()!;

      emit(
        CaregiverDashboardLoaded(
          patientName: patientData['name'] ?? 'Unknown',
          age: int.tryParse(patientData['age']?.toString() ?? '0') ?? 0,
          gender: patientData['gender'] ?? 'Unknown',
          email: patientData['email'] ?? 'Unknown',
          batteryLevel: 100,
          address: 'Not available yet',
          indoorLocation: 'Not available yet',
          accuracy: 0,
          lastCameraRequest: '.',
        ),
      );
    } catch (e) {
      emit(CaregiverDashboardError(e.toString()));
    }
  }

  void requestCameraAccess() async {
    emit(CaregiverDashboardLoading());
    await Future.delayed(const Duration(seconds: 1));
    emit(CaregiverDashboardCameraRequested());
    await Future.delayed(const Duration(seconds: 2));
    loadPatientData(); // Refresh
  }

  /// Called when a patient card is tapped from the All Patients page
  void loadPatientByModel(PatientModel patient) {
    emit(CaregiverDashboardLoaded(
      patientName: patient.name,
      age: patient.age,
      gender: patient.gender,
      email: patient.email,
      batteryLevel: patient.batteryLevel,
      address: patient.location,
      indoorLocation: patient.location,
      accuracy: 0,
      lastCameraRequest: '.',
    ));
  }
}
