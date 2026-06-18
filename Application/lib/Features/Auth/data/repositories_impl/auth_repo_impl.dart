import 'package:firebase_auth/firebase_auth.dart';
import 'package:wheelsy_version1_app/Features/Auth/data/data_sources/auth_data_source.dart';
import 'package:wheelsy_version1_app/Features/Auth/domain/entities/app_user.dart';
import 'package:wheelsy_version1_app/Features/Auth/domain/repositories/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final AuthDataSource _authDataSource;

  AuthRepoImpl({required AuthDataSource authDataSource})
      : _authDataSource = authDataSource;

  @override
  Future<AppUser> login(String email, String password) async {
    try {
      return await _authDataSource.login(email, password);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<AppUser> registerCaregiver(String email, String password, String? name, String? age, String? gender) async {
    try {
      return await _authDataSource.registerCaregiver(email, password, name, age, gender);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<AppUser> registerPatient(String email, String password, String? otp, String? name, String? age, String? gender) async {
    try {
      return await _authDataSource.registerPatient(email, password, otp, name, age, gender);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<void> linkPatientWithCaregiver(String otp) async {
    try {
      await _authDataSource.linkPatientWithCaregiver(otp);
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is strictly invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'email-already-in-use':
        return 'The email address is already in use by another account.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'weak-password':
        return 'The password provided is too weak.';
      default:
        return 'Authentication failed. Please try again later.';
    }
  }
}
