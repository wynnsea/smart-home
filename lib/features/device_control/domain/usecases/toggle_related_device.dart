import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/ac_state.dart';
import '../repositories/device_control_repository.dart';

final class ToggleRelatedDeviceParams extends Equatable {
  const ToggleRelatedDeviceParams({required this.deviceId, required this.isOn});

  final String deviceId;
  final bool isOn;

  @override
  List<Object?> get props => [deviceId, isOn];
}

class ToggleRelatedDevice
    implements UseCase<AcDeviceState, ToggleRelatedDeviceParams> {
  const ToggleRelatedDevice(this._repository);

  final DeviceControlRepository _repository;

  @override
  Future<AcDeviceState> call(ToggleRelatedDeviceParams params) {
    return _repository.toggleRelatedDevice(
      deviceId: params.deviceId,
      isOn: params.isOn,
    );
  }
}
