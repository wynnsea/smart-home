part of 'settings_bloc.dart';

enum SettingsStatus { initial, loading, loaded, failure }

final class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings,
    this.errorMessage,
    this.reduceMotion = false,
  });

  final SettingsStatus status;
  final SmartSettings? settings;
  final String? errorMessage;

  /// Pilihan "Kurangi Gerakan" di aplikasi. Preferensi tampilan milik
  /// perangkat ini, jadi sengaja tidak ikut disinkronkan ke server bersama
  /// [settings]; nilainya berlaku selama sesi aplikasi berjalan.
  final bool reduceMotion;

  SettingsState copyWith({
    SettingsStatus? status,
    SmartSettings? settings,
    String? errorMessage,
    bool? reduceMotion,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      errorMessage: errorMessage ?? this.errorMessage,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }

  @override
  List<Object?> get props => [status, settings, errorMessage, reduceMotion];
}
