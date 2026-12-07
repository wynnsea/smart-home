import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/device.dart';
import '../repositories/home_repository.dart';

final class ToggleDeviceParams extends Equatable {
  const ToggleDeviceParams({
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

class ToggleDevice implements UseCase<Device, ToggleDeviceParams> {
  const ToggleDevice(this._repository);

  final HomeRepository _repository;

  @override
  Future<Device> call(ToggleDeviceParams params) {
    return _repository.toggleDevice(
      roomId: params.roomId,
      deviceId: params.deviceId,
      isOn: params.isOn,
    );
  }
}
