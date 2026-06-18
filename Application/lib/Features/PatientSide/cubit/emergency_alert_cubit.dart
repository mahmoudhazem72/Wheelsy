import 'package:flutter_bloc/flutter_bloc.dart';

part 'emergency_alert_state.dart';

class EmergencyAlertCubit extends Cubit<EmergencyAlertState> {
  EmergencyAlertCubit() : super(const EmergencyAlertState());

  /// Call your use-case / repository here.
  Future<void> cancelAlert() async {
    // TODO: await cancelAlertUseCase();
    emit(state.copyWith(status: EmergencyAlertStatus.cancelled));
  }
}