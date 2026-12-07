part of 'ac_bloc.dart';

sealed class AcEvent extends Equatable {
  const AcEvent();

  @override
  List<Object?> get props => const [];
}

final class AcStarted extends AcEvent {
  const AcStarted();
}

final class AcPowerToggled extends AcEvent {
  const AcPowerToggled(this.isOn);

  final bool isOn;

  @override
  List<Object?> get props => [isOn];
}

final class AcTemperatureChanged extends AcEvent {
  const AcTemperatureChanged(this.temperature);

  final int temperature;

  @override
  List<Object?> get props => [temperature];
}

final class AcModeSelected extends AcEvent {
  const AcModeSelected(this.mode);

  final AcMode mode;

  @override
  List<Object?> get props => [mode];
}

final class AcRelatedDeviceToggled extends AcEvent {
  const AcRelatedDeviceToggled({required this.deviceId, required this.isOn});

  final String deviceId;
  final bool isOn;

  @override
  List<Object?> get props => [deviceId, isOn];
}
