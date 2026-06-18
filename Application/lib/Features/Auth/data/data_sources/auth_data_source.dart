import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wheelsy_version1_app/Features/Auth/domain/entities/app_user.dart';

class AuthDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthDataSource({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  Future<AppUser> login(String email, String password) async {
    final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = userCredential.user!.uid;

    final docSnap = await _firestore.collection('users').doc(uid).get();

    if (!docSnap.exists) {
      throw Exception('User data not found in database.');
    }

    return AppUser.fromMap(docSnap.data()!, uid);
  }

  Future<AppUser> registerPatient(String email, String password, String? otp, String? name, String? age, String? gender) async {
    // 1. Verify OTP uniqueness (QR Code scanned only once)
    if (otp != null && otp.isNotEmpty) {
      final snapshot = await _firestore
          .collection('users')
          .where('otp', isEqualTo: otp)
          .get();
          
      if (snapshot.docs.isNotEmpty) {
        throw Exception('This QR Code has already been registered. Please use a unique wheelchair QR.');
      }
    }

    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = userCredential.user!.uid;
    await userCredential.user!.sendEmailVerification();

    final appUser = AppUser(
      uid: uid,
      email: email,
      role: 'patient',
      otp: otp,
      name: name,
      age: age,
      gender: gender,
    );

    await _firestore.collection('users').doc(uid).set(appUser.toMap());

    return appUser;
  }

  Future<AppUser> registerCaregiver(String email, String password, String? name, String? age, String? gender) async {
    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = userCredential.user!.uid;
    await userCredential.user!.sendEmailVerification();

    final appUser = AppUser(
      uid: uid,
      email: email,
      role: 'caregiver',
      name: name,
      age: age,
      gender: gender,
    );

    await _firestore.collection('users').doc(uid).set(appUser.toMap());

    return appUser;
  }

  Future<void> linkPatientWithCaregiver(String otp) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated caregiver found.');
    }

    final querySnapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'patient')
        .where('otp', isEqualTo: otp)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw Exception('No patient found with this OTP code.');
    }

    final patientDoc = querySnapshot.docs.first;
    final patientUid = patientDoc.id;

    // Check if already linked
    final caregiverDoc = await _firestore.collection('users').doc(currentUser.uid).get();
    final data = caregiverDoc.data() ?? {};
    
    final existingIds = (data['linkedPatientIds'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? [];
    
    if (existingIds.contains(patientUid)) {
      throw Exception('This patient is already linked to your account.');
    }

    // Check if blocked by the patient
    final blockedIds = (data['blockedPatientIds'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? [];

    if (blockedIds.contains(patientUid)) {
      throw Exception('You are not allowed to link with this patient.');
    }
    if (existingIds.contains(patientUid)) {
      throw Exception('This patient is already linked to your account.');
    }

    // Use arrayUnion to append without overwriting previous patients
    await _firestore.collection('users').doc(currentUser.uid).update({
      'linkedPatientIds': FieldValue.arrayUnion([patientUid]),
      'linkedPatientId': patientUid, // Keep last linked for dashboard default
    });

    // Also update the patient document to include this caregiver
    await _firestore.collection('users').doc(patientUid).update({
      'linkedCaregiverIds': FieldValue.arrayUnion([currentUser.uid]),
    });
  }

  Future<void> unlinkCaregiverFromPatient(String caregiverId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated patient found.');
    }

    final batch = _firestore.batch();
    final patientRef = _firestore.collection('users').doc(currentUser.uid);
    final caregiverRef = _firestore.collection('users').doc(caregiverId);

    // 1. Remove caregiver from patient
    batch.update(patientRef, {
      'linkedCaregiverIds': FieldValue.arrayRemove([caregiverId]),
    });

    // 2. Remove patient from caregiver
    batch.update(caregiverRef, {
      'linkedPatientIds': FieldValue.arrayRemove([currentUser.uid]),
    });

    // 3. Block this caregiver from relinking to this patient
    batch.update(caregiverRef, {
      'blockedPatientIds': FieldValue.arrayUnion([currentUser.uid]),
    });

    await batch.commit();
  }
}
