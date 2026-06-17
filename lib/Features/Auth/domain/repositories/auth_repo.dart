import 'package:wheelsy_version1_app/Features/Auth/domain/entities/app_user.dart';

abstract class AuthRepo {
  Future<AppUser> login(String email, String password);
  Future<AppUser> registerPatient(String email, String password, String? otp, String? name, String? age, String? gender);
  Future<AppUser> registerCaregiver(String email, String password, String? name, String? age, String? gender);
  Future<void> linkPatientWithCaregiver(String otp);
}
