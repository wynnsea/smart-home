import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/energy_usage.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_energy_usage.dart';
import '../../domain/usecases/get_rooms.dart';
import '../../domain/usecases/get_user_profile.dart';
import '../../domain/usecases/toggle_device.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._getRooms,
    required this._getEnergyUsage,
    required this._getUserProfile,
    required this._toggleDevice,
  }) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRoomSelected>(_onRoomSelected);
    on<HomeDeviceToggled>(_onDeviceToggled);
    on<HomeSceneApplied>(_onSceneApplied);
  }

  final GetRooms _getRooms;
  final GetEnergyUsage _getEnergyUsage;
  final GetUserProfile _getUserProfile;
  final ToggleDevice _toggleDevice;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final results = await Future.wait([
        _getRooms(const NoParams()),
        _getEnergyUsage(const NoParams()),
        _getUserProfile(const NoParams()),
      ]);
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          rooms: results[0] as List<Room>,
          energyUsage: results[1] as EnergyUsage,
          userProfile: results[2] as UserProfile,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onRoomSelected(HomeRoomSelected event, Emitter<HomeState> emit) {
    if (event.index == state.selectedRoomIndex ||
        event.index < 0 ||
        event.index >= state.rooms.length) {
      return;
    }
    emit(
      state.copyWith(
        previousRoomIndex: state.selectedRoomIndex,
        selectedRoomIndex: event.index,
      ),
    );
  }

  Future<void> _onDeviceToggled(
    HomeDeviceToggled event,
    Emitter<HomeState> emit,
  ) async {
    final previousRooms = state.rooms;
    final optimisticRooms = previousRooms.map((room) {
      if (room.id != event.roomId) return room;
      final updatedDevices = room.devices.map((device) {
        if (device.id != event.deviceId) return device;
        return device.copyWith(isOn: event.isOn);
      }).toList();
      return room.copyWith(devices: updatedDevices);
    }).toList();

    emit(state.copyWith(rooms: optimisticRooms));

    try {
      await _toggleDevice(
        ToggleDeviceParams(
          roomId: event.roomId,
          deviceId: event.deviceId,
          isOn: event.isOn,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          rooms: previousRooms,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onSceneApplied(HomeSceneApplied event, Emitter<HomeState> emit) {
    final updatedRooms = state.rooms.map((room) {
      final devices = room.devices.map((device) {
        final bool nextIsOn = switch (event.sceneKey) {
          'pergi' => device.id == 'tr-lampu-1',
          'tidur' =>
            device.id == 'k1-tumblr' ||
                device.id == 'k1-kipas' ||
                device.id == 'tr-lampu-1',
          'hemat' => device.id == 'rt-lampu' || device.id == 'k1-tumblr',
          _ =>
            device.id == 'rt-lampu' ||
                device.id == 'rt-kipas' ||
                device.id == 'k1-tumblr' ||
                device.id == 'k1-kipas' ||
                device.id == 'tr-lampu-1',
        };
        return device.copyWith(isOn: nextIsOn);
      }).toList();
      return room.copyWith(devices: devices);
    }).toList();

    emit(state.copyWith(rooms: updatedRooms));
  }
}
