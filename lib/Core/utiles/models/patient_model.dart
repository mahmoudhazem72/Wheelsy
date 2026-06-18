class PatientModel {
  final String uid;
  final String name;
  final int age;
  final String gender;
  final String email;
  final int batteryLevel;
  final String location;
  final bool isActive;

  PatientModel({
    required this.uid,
    required this.name,
    required this.age,
    required this.gender,
    required this.email,
    required this.batteryLevel,
    required this.location,
    required this.isActive,
  });
}
