import '../../../../core/usecase/usecase.dart';
import '../entities/ac_state.dart';
import '../repositories/device_control_repository.dart';

class SetAcMode implements UseCase<AcDeviceState, AcMode> {
  const SetAcMode(this._repository);

  final DeviceControlRepository _repository;

  @override
  Future<AcDeviceState> call(AcMode mode) => _repository.setAcMode(mode);
}
