abstract class CaregiverDashboardState {}

class CaregiverDashboardInitial extends CaregiverDashboardState {}
class CaregiverDashboardLoading extends CaregiverDashboardState {}

class CaregiverDashboardNoPatient extends CaregiverDashboardState {}

class CaregiverDashboardError extends CaregiverDashboardState {
  final String message;
  CaregiverDashboardError(this.message);
}

class CaregiverDashboardLoaded extends CaregiverDashboardState {
  final String patientName;
  final int age;
  final String gender;
  final String email;
  final int batteryLevel;
  final String address;
  final String indoorLocation;
  final int accuracy;
  final String lastCameraRequest;

  CaregiverDashboardLoaded({
    required this.patientName,
    required this.age,
    required this.gender,
    required this.email,
    required this.batteryLevel,
    required this.address,
    required this.indoorLocation,
    required this.accuracy,
    required this.lastCameraRequest,
  });
}

class CaregiverDashboardCameraRequested extends CaregiverDashboardState {}