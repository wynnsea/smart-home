import '../../../../core/usecase/usecase.dart';
import '../entities/ac_state.dart';
import '../repositories/device_control_repository.dart';

class SetAcPower implements UseCase<AcDeviceState, bool> {
  const SetAcPower(this._repository);

  final DeviceControlRepository _repository;

  @override
  Future<AcDeviceState> call(bool isOn) => _repository.setAcPower(isOn);
}
