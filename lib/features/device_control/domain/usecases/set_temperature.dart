import '../../../../core/usecase/usecase.dart';
import '../entities/ac_state.dart';
import '../repositories/device_control_repository.dart';

class SetTemperature implements UseCase<AcDeviceState, int> {
  const SetTemperature(this._repository);

  final DeviceControlRepository _repository;

  @override
  Future<AcDeviceState> call(int temperature) =>
      _repository.setTemperature(temperature);
}
