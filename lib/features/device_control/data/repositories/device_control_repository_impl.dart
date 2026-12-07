import '../../domain/entities/ac_state.dart';
import '../../domain/repositories/device_control_repository.dart';
import '../datasources/device_control_local_datasource.dart';

class DeviceControlRepositoryImpl implements DeviceControlRepository {
  const DeviceControlRepositoryImpl(this._localDataSource);

  final DeviceControlLocalDataSource _localDataSource;

  @override
  Future<AcDeviceState> getAcState() => _localDataSource.getAcState();

  @override
  Future<AcDeviceState> setTemperature(int temperature) =>
      _localDataSource.setTemperature(temperature);

  @override
  Future<AcDeviceState> setAcMode(AcMode mode) =>
      _localDataSource.setAcMode(mode);

  @override
  Future<AcDeviceState> setAcPower(bool isOn) =>
      _localDataSource.setAcPower(isOn);

  @override
  Future<AcDeviceState> toggleRelatedDevice({
    required String deviceId,
    required bool isOn,
  }) {
    return _localDataSource.toggleRelatedDevice(deviceId: deviceId, isOn: isOn);
  }
}
