
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Core/utiles/models/patient_model.dart';
import 'all_patients_state.dart';

class AllPatientsCubit extends Cubit<AllPatientsState> {
  AllPatientsCubit() : super(AllPatientsInitial()) {
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    emit(AllPatientsLoading());
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        emit(AllPatientsLoaded([]));
        return;
      }

      // Get all linked patient IDs from the caregiver's document
      final caregiverDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final rawIds = caregiverDoc.data()?['linkedPatientIds'] as List<dynamic>?;
      final linkedPatientIds = rawIds?.map((e) => e.toString()).toList() ?? [];

      if (linkedPatientIds.isEmpty) {
        emit(AllPatientsLoaded([]));
        return;
      }

      // Fetch all linked patient documents in parallel
      final futures = linkedPatientIds.map((patientId) =>
          FirebaseFirestore.instance.collection('users').doc(patientId).get());
      final patientDocs = await Future.wait(futures);

      final patients = <PatientModel>[];
      for (final doc in patientDocs) {
        if (!doc.exists) continue;
        final data = doc.data()!;
        patients.add(PatientModel(
          uid: doc.id,
          name: data['name'] ?? 'Unknown',
          age: int.tryParse(data['age']?.toString() ?? '0') ?? 0,
          gender: data['gender'] ?? 'Unknown',
          email: data['email'] ?? 'Unknown',
          batteryLevel: 100,
          location: 'Not available yet',
          isActive: true,
        ));
      }

      emit(AllPatientsLoaded(patients));
    } catch (e) {
      emit(AllPatientsLoaded([]));
    }
  }

  void refresh() => _loadPatients();
}
