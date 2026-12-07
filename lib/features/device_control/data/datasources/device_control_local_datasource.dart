import '../../../home/domain/entities/device.dart';
import '../../domain/entities/ac_state.dart';

abstract interface class DeviceControlLocalDataSource {
  Future<AcDeviceState> getAcState();
  Future<AcDeviceState> setTemperature(int temperature);
  Future<AcDeviceState> setAcMode(AcMode mode);
  Future<AcDeviceState> setAcPower(bool isOn);
  Future<AcDeviceState> toggleRelatedDevice({
    required String deviceId,
    required bool isOn,
  });
}

class DeviceControlLocalDataSourceImpl implements DeviceControlLocalDataSource {
  DeviceControlLocalDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 300),
  });

  final Duration simulatedDelay;

  final Map<String, dynamic> _acJson = {
    'isOn': true,
    'suhu': 3,
    'mode': 'otomatis',
    'relatedDevices': <Map<String, dynamic>>[
      {
        'id': 'rel-lampu-rt',
        'nama': 'Lampu Ruang Tamu',
        'activeLabel': 'Aktif selama 3 jam',
        'statusText': 'Aktif selama 3 jam',
        'type': 'lampu',
        'isOn': true,
      },
      {
        'id': 'rel-tumblr',
        'nama': 'Lampu Tumblr',
        'activeLabel': 'Aktif selama 2 jam',
        'statusText': 'Aktif selama 2 jam',
        'type': 'lampuTumblr',
        'isOn': true,
      },
      {
        'id': 'rel-teras',
        'nama': 'Lampu Teras 1',
        'activeLabel': 'Aktif baru saja',
        'statusText': 'Offline',
        'type': 'lampu',
        'isOn': false,
      },
    ],
  };

  AcDeviceState _parseState() {
    final modeName = _acJson['mode'] as String;
    final mode = AcMode.values.firstWhere(
      (item) => item.name == modeName,
      orElse: () => AcMode.otomatis,
    );

    final rawDevices = _acJson['relatedDevices'] as List<Map<String, dynamic>>;
    final devices = rawDevices.map((item) {
      final typeName = item['type'] as String;
      final type = DeviceType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => DeviceType.lampu,
      );
      return RelatedDevice(
        id: item['id'] as String,
        nama: item['nama'] as String,
        statusText: item['statusText'] as String,
        type: type,
        isOn: item['isOn'] as bool,
      );
    }).toList();

    return AcDeviceState(
      isOn: _acJson['isOn'] as bool,
      suhu: _acJson['suhu'] as int,
      mode: mode,
      relatedDevices: devices,
    );
  }

  @override
  Future<AcDeviceState> getAcState() async {
    await Future<void>.delayed(simulatedDelay);
    return _parseState();
  }

  @override
  Future<AcDeviceState> setTemperature(int temperature) async {
    await Future<void>.delayed(simulatedDelay);
    _acJson['suhu'] = temperature.clamp(1, 5);
    return _parseState();
  }

  @override
  Future<AcDeviceState> setAcMode(AcMode mode) async {
    await Future<void>.delayed(simulatedDelay);
    _acJson['mode'] = mode.name;
    return _parseState();
  }

  @override
  Future<AcDeviceState> setAcPower(bool isOn) async {
    await Future<void>.delayed(simulatedDelay);
    _acJson['isOn'] = isOn;
    return _parseState();
  }

  @override
  Future<AcDeviceState> toggleRelatedDevice({
    required String deviceId,
    required bool isOn,
  }) async {
    await Future<void>.delayed(simulatedDelay);
    final rawDevices = _acJson['relatedDevices'] as List<Map<String, dynamic>>;
    for (final item in rawDevices) {
      if (item['id'] == deviceId) {
        item['isOn'] = isOn;
        item['statusText'] = isOn ? item['activeLabel'] as String : 'Offline';
        break;
      }
    }
    return _parseState();
  }
}
