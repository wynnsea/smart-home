part of 'settings_bloc.dart';

enum SettingsStatus { initial, loading, loaded, failure }

final class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings,
    this.errorMessage,
  });

  final SettingsStatus status;
  final SmartSettings? settings;
  final String? errorMessage;

  SettingsState copyWith({
    SettingsStatus? status,
    SmartSettings? settings,
    String? errorMessage,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, settings, errorMessage];
}
