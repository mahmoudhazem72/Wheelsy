import 'package:wheelsy_version1_app/Core/utiles/models/patient_model.dart';

abstract class AllPatientsState {}

class AllPatientsInitial extends AllPatientsState {}

class AllPatientsLoading extends AllPatientsState {}

class AllPatientsLoaded extends AllPatientsState {
  final List<PatientModel> patients;
  AllPatientsLoaded(this.patients);
}
