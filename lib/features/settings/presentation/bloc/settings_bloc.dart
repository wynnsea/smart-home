import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/smart_settings.dart';
import '../../domain/usecases/settings_usecases.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({required this._getSettings, required this._saveSettings})
    : super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<SettingsSceneSelected>(_onSceneSelected);
    on<SettingsPreferenceToggled>(_onPreferenceToggled);
    on<SettingsScheduleToggled>(_onScheduleToggled);
    on<SettingsReduceMotionToggled>(_onReduceMotionToggled);
  }

  final GetSmartSettings _getSettings;
  final SaveSmartSettings _saveSettings;

  Future<void> _onStarted(
    SettingsStarted event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading));
    try {
      final settings = await _getSettings(const NoParams());
      emit(state.copyWith(status: SettingsStatus.loaded, settings: settings));
    } catch (error) {
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onSceneSelected(
    SettingsSceneSelected event,
    Emitter<SettingsState> emit,
  ) async {
    final current = state.settings;
    if (current == null || current.activeScene == event.scene) return;
    final updated = current.copyWith(activeScene: event.scene);
    emit(state.copyWith(settings: updated));
    await _saveSettings(updated);
  }

  Future<void> _onPreferenceToggled(
    SettingsPreferenceToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final current = state.settings;
    if (current == null) return;
    final updated = current.copyWith(
      smartNotifications: event.smartNotifications,
      autoEcoMode: event.autoEcoMode,
      fingerprintLock: event.fingerprintLock,
      autoSync: event.autoSync,
    );
    emit(state.copyWith(settings: updated));
    await _saveSettings(updated);
  }

  Future<void> _onScheduleToggled(
    SettingsScheduleToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final current = state.settings;
    if (current == null) return;
    final updatedSchedules = current.schedules.map((item) {
      if (item.id != event.scheduleId) return item;
      return item.copyWith(isActive: event.isActive);
    }).toList();
    final updated = current.copyWith(schedules: updatedSchedules);
    emit(state.copyWith(settings: updated));
    await _saveSettings(updated);
  }

  void _onReduceMotionToggled(
    SettingsReduceMotionToggled event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(reduceMotion: event.enabled));
  }
}
