import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/ac_state.dart';
import '../../domain/usecases/get_ac_state.dart';
import '../../domain/usecases/set_ac_mode.dart';
import '../../domain/usecases/set_ac_power.dart';
import '../../domain/usecases/set_temperature.dart';
import '../../domain/usecases/toggle_related_device.dart';

part 'ac_event.dart';
part 'ac_state.dart';

class AcBloc extends Bloc<AcEvent, AcState> {
  AcBloc({
    required this._getAcState,
    required this._setTemperature,
    required this._setAcMode,
    required this._setAcPower,
    required this._toggleRelatedDevice,
  }) : super(const AcState()) {
    on<AcStarted>(_onStarted);
    on<AcPowerToggled>(_onPowerToggled);
    on<AcTemperatureChanged>(_onTemperatureChanged);
    on<AcModeSelected>(_onModeSelected);
    on<AcRelatedDeviceToggled>(_onRelatedDeviceToggled);
  }

  final GetAcState _getAcState;
  final SetTemperature _setTemperature;
  final SetAcMode _setAcMode;
  final SetAcPower _setAcPower;
  final ToggleRelatedDevice _toggleRelatedDevice;

  Future<void> _onStarted(AcStarted event, Emitter<AcState> emit) async {
    emit(state.copyWith(status: AcStatus.loading));
    try {
      final ac = await _getAcState(const NoParams());
      emit(
        state.copyWith(
          status: AcStatus.loaded,
          isOn: ac.isOn,
          suhu: ac.suhu,
          previousSuhu: ac.suhu,
          mode: ac.mode,
          relatedDevices: ac.relatedDevices,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: AcStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onPowerToggled(
    AcPowerToggled event,
    Emitter<AcState> emit,
  ) async {
    final previous = state.isOn;
    emit(state.copyWith(isOn: event.isOn));
    try {
      await _setAcPower(event.isOn);
    } catch (error) {
      emit(
        state.copyWith(
          status: AcStatus.failure,
          isOn: previous,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onTemperatureChanged(
    AcTemperatureChanged event,
    Emitter<AcState> emit,
  ) async {
    final clamped = event.temperature.clamp(1, 5);
    if (clamped == state.suhu) return;
    final previous = state.suhu;
    emit(state.copyWith(previousSuhu: previous, suhu: clamped));
    try {
      await _setTemperature(clamped);
    } catch (error) {
      emit(
        state.copyWith(
          status: AcStatus.failure,
          suhu: previous,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onModeSelected(
    AcModeSelected event,
    Emitter<AcState> emit,
  ) async {
    if (event.mode == state.mode) return;
    final previous = state.mode;
    emit(state.copyWith(mode: event.mode));
    try {
      await _setAcMode(event.mode);
    } catch (error) {
      emit(
        state.copyWith(
          status: AcStatus.failure,
          mode: previous,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onRelatedDeviceToggled(
    AcRelatedDeviceToggled event,
    Emitter<AcState> emit,
  ) async {
    final previousDevices = state.relatedDevices;
    final optimisticDevices = previousDevices.map((device) {
      if (device.id != event.deviceId) return device;
      return device.copyWith(
        isOn: event.isOn,
        statusText: event.isOn ? 'Aktif sekarang' : 'Offline',
      );
    }).toList();

    emit(state.copyWith(relatedDevices: optimisticDevices));
    try {
      final updated = await _toggleRelatedDevice(
        ToggleRelatedDeviceParams(deviceId: event.deviceId, isOn: event.isOn),
      );
      emit(state.copyWith(relatedDevices: updated.relatedDevices));
    } catch (error) {
      emit(
        state.copyWith(
          status: AcStatus.failure,
          relatedDevices: previousDevices,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
