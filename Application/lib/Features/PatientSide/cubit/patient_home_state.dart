abstract class PatientHomeState {}

class PatientHomeInitial extends PatientHomeState {}

class PatientHomeLoading extends PatientHomeState {}

class PatientHomeLoaded extends PatientHomeState {
  final String patientName;
  final List<CaregiverInfo> caregivers;

  PatientHomeLoaded({
    required this.patientName,
    required this.caregivers,
  });
}

class PatientHomeError extends PatientHomeState {
  final String message;

  PatientHomeError(this.message);
}

class CaregiverInfo {
  final String uid;
  final String name;
  final String age;
  final String gender;

  CaregiverInfo({
    required this.uid,
    required this.name,
    required this.age,
    required this.gender,
  });
}
