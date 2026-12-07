part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => const [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeRoomSelected extends HomeEvent {
  const HomeRoomSelected(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class HomeDeviceToggled extends HomeEvent {
  const HomeDeviceToggled({
    required this.roomId,
    required this.deviceId,
    required this.isOn,
  });

  final String roomId;
  final String deviceId;
  final bool isOn;

  @override
  List<Object?> get props => [roomId, deviceId, isOn];
}

final class HomeSceneApplied extends HomeEvent {
  const HomeSceneApplied(this.sceneKey);

  final String sceneKey;

  @override
  List<Object?> get props => [sceneKey];
}
