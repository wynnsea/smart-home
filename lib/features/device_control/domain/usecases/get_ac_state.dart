import '../../../../core/usecase/usecase.dart';
import '../entities/ac_state.dart';
import '../repositories/device_control_repository.dart';

class GetAcState implements UseCase<AcDeviceState, NoParams> {
  const GetAcState(this._repository);

  final DeviceControlRepository _repository;

  @override
  Future<AcDeviceState> call(NoParams params) => _repository.getAcState();
}
