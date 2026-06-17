import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class PatientRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String? otp;
  final String? name;
  final String? age;
  final String? gender;

  const PatientRegisterRequested({
    required this.email,
    required this.password,
    this.otp,
    this.name,
    this.age,
    this.gender,
  });

  @override
  List<Object?> get props => [email, password, otp, name, age, gender];
}

class CaregiverRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String? name;
  final String? age;
  final String? gender;

  const CaregiverRegisterRequested({
    required this.email,
    required this.password,
    this.name,
    this.age,
    this.gender,
  });

  @override
  List<Object?> get props => [email, password, name, age, gender];
}

class CaregiverLinkPatientRequested extends AuthEvent {
  final String otp;

  const CaregiverLinkPatientRequested({required this.otp});

  @override
  List<Object?> get props => [otp];
}
