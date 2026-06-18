part of 'emergency_alert_cubit.dart';

enum EmergencyAlertStatus { sending, cancelled }

class EmergencyAlertState {
  const EmergencyAlertState({this.status = EmergencyAlertStatus.sending});

  final EmergencyAlertStatus status;

  bool get isSending => status == EmergencyAlertStatus.sending;

  EmergencyAlertState copyWith({EmergencyAlertStatus? status}) =>
      EmergencyAlertState(status: status ?? this.status);
}