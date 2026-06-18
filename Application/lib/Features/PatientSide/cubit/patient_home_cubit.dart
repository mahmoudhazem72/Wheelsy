import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  PatientHomeCubit() : super(PatientHomeInitial()) {
    loadData();
  }

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> loadData() async {
    emit(PatientHomeLoading());
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        emit(PatientHomeError('No logged-in patient found.'));
        return;
      }

      // Fetch patient doc for name & linkedCaregiverIds
      final patientDoc = await _firestore.collection('users').doc(uid).get();
      if (!patientDoc.exists) {
        emit(PatientHomeError('Patient profile not found.'));
        return;
      }

      final data = patientDoc.data()!;
      final patientName = data['name'] as String? ?? 'Patient';

      final rawIds =
          data['linkedCaregiverIds'] as List<dynamic>?;
      final caregiverIds =
          rawIds?.map((e) => e.toString()).toList() ?? [];

      if (caregiverIds.isEmpty) {
        emit(PatientHomeLoaded(
          patientName: patientName,
          caregivers: const [],
        ));
        return;
      }

      // Fetch each caregiver doc in parallel
      final futures = caregiverIds.map(
        (id) => _firestore.collection('users').doc(id).get(),
      );
      final docs = await Future.wait(futures);

      final caregivers = <CaregiverInfo>[];
      for (final doc in docs) {
        if (!doc.exists) continue;
        final d = doc.data()!;
        caregivers.add(CaregiverInfo(
          uid: doc.id,
          name: d['name'] as String? ?? 'Unknown',
          age: d['age']?.toString() ?? 'N/A',
          gender: d['gender'] as String? ?? 'N/A',
        ));
      }

      emit(PatientHomeLoaded(
        patientName: patientName,
        caregivers: caregivers,
      ));
    } catch (e) {
      emit(PatientHomeError(e.toString()));
    }
  }

  /// Patient leaves (unlinks) a caregiver.
  ///  1. Remove caregiverId from patient's linkedCaregiverIds
  ///  2. Remove patientId from caregiver's linkedPatientIds + linkedPatientId
  ///  3. Add patientId to caregiver's blockedPatientIds (prevents re-linking)
  Future<void> unlinkCaregiver(String caregiverId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      final batch = _firestore.batch();

      final patientRef = _firestore.collection('users').doc(uid);
      final caregiverRef = _firestore.collection('users').doc(caregiverId);

      // Step 1 – remove caregiver from patient's list
      batch.update(patientRef, {
        'linkedCaregiverIds': FieldValue.arrayRemove([caregiverId]),
      });

      // Step 2 – remove patient from caregiver's list(s)
      batch.update(caregiverRef, {
        'linkedPatientIds': FieldValue.arrayRemove([uid]),
        // Also clear the single-value field if it matches
        'linkedPatientId': FieldValue.delete(),
      });

      // Step 3 – block this patient on the caregiver's doc
      batch.update(caregiverRef, {
        'blockedPatientIds': FieldValue.arrayUnion([uid]),
      });

      await batch.commit();

      // Refresh state
      await loadData();
    } catch (e) {
      // Reload to keep UI consistent even if there's an error
      await loadData();
    }
  }
}
