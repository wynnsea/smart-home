part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => const [];
}

final class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

final class SettingsSceneSelected extends SettingsEvent {
  const SettingsSceneSelected(this.scene);

  final SmartScene scene;

  @override
  List<Object?> get props => [scene];
}

final class SettingsPreferenceToggled extends SettingsEvent {
  const SettingsPreferenceToggled({
    this.smartNotifications,
    this.autoEcoMode,
    this.fingerprintLock,
    this.autoSync,
  });

  final bool? smartNotifications;
  final bool? autoEcoMode;
  final bool? fingerprintLock;
  final bool? autoSync;

  @override
  List<Object?> get props => [
    smartNotifications,
    autoEcoMode,
    fingerprintLock,
    autoSync,
  ];
}

final class SettingsScheduleToggled extends SettingsEvent {
  const SettingsScheduleToggled({
    required this.scheduleId,
    required this.isActive,
  });

  final String scheduleId;
  final bool isActive;

  @override
  List<Object?> get props => [scheduleId, isActive];
}

final class SettingsReduceMotionToggled extends SettingsEvent {
  const SettingsReduceMotionToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
