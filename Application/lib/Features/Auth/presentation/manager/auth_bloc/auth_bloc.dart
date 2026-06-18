import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheelsy_version1_app/Features/Auth/domain/repositories/auth_repo.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_event.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepo _authRepo;

  AuthBloc({required AuthRepo authRepo})
      : _authRepo = authRepo,
        super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<PatientRegisterRequested>(_onPatientRegisterRequested);
    on<CaregiverRegisterRequested>(_onCaregiverRegisterRequested);
    on<CaregiverLinkPatientRequested>(_onCaregiverLinkPatientRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepo.login(event.email, event.password);
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onPatientRegisterRequested(
    PatientRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepo.registerPatient(
        event.email,
        event.password,
        event.otp,
        event.name,
        event.age,
        event.gender,
      );
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onCaregiverRegisterRequested(
    CaregiverRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepo.registerCaregiver(
        event.email,
        event.password,
        event.name,
        event.age,
        event.gender,
      );
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onCaregiverLinkPatientRequested(
    CaregiverLinkPatientRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepo.linkPatientWithCaregiver(event.otp);
      emit(const AuthLinkSuccess());
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
