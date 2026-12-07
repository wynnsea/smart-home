import '../entities/ac_state.dart';

abstract interface class DeviceControlRepository {
  Future<AcDeviceState> getAcState();
  Future<AcDeviceState> setTemperature(int temperature);
  Future<AcDeviceState> setAcMode(AcMode mode);
  Future<AcDeviceState> setAcPower(bool isOn);
  Future<AcDeviceState> toggleRelatedDevice({
    required String deviceId,
    required bool isOn,
  });
}
