import '../../../../core/network/api_client.dart';
import '../../../home/domain/entities/device.dart';
import '../../domain/entities/ac_state.dart';
import 'device_control_local_datasource.dart';

class DeviceControlRemoteDataSource implements DeviceControlLocalDataSource {
  DeviceControlRemoteDataSource({
    required ApiClient apiClient,
    required DeviceControlLocalDataSource fallback,
    this.primaryDeviceId = 'rt-kipas',
  }) : _apiClient = apiClient,
       _fallback = fallback;

  final ApiClient _apiClient;
  final DeviceControlLocalDataSource _fallback;
  final String primaryDeviceId;

  Future<AcDeviceState> _fetchFromRooms() async {
    final data = await _apiClient.getJson('/api/rooms');
    final rawRooms = data['rooms'] as List<dynamic>;

    Map<String, dynamic>? primaryDevice;
    final related = <RelatedDevice>[];
    const relatedOrder = ['rt-lampu', 'k1-tumblr', 'tr-lampu-1'];
    final relatedById = <String, Map<String, dynamic>>{};

    for (final roomItem in rawRooms) {
      final roomMap = roomItem as Map<String, dynamic>;
      final devices = roomMap['devices'] as List<dynamic>;
      for (final rawDev in devices) {
        final dev = rawDev as Map<String, dynamic>;
        final id = dev['id'] as String;
        if (id == primaryDeviceId) {
          primaryDevice = dev;
        }
        if (relatedOrder.contains(id)) {
          relatedById[id] = dev;
        }
      }
    }

    for (final id in relatedOrder) {
      final dev = relatedById[id];
      if (dev == null) continue;
      final isOn = dev['isOn'] as bool;
      final isOnline = (dev['isOnline'] as bool?) ?? true;
      final typeName = dev['type'] as String;
      final type = DeviceType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => DeviceType.lampu,
      );
      related.add(
        RelatedDevice(
          id: id,
          nama: dev['nama'] as String,
          statusText: !isOnline
              ? 'Offline'
              : (isOn ? 'Aktif sekarang' : 'Mati'),
          type: type,
          isOn: isOn,
        ),
      );
    }

    final modeName = (primaryDevice?['mode'] as String?) ?? 'otomatis';
    final mode = AcMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => AcMode.otomatis,
    );

    return AcDeviceState(
      isOn: (primaryDevice?['isOn'] as bool?) ?? true,
      suhu: ((primaryDevice?['speed'] as num?)?.toInt() ?? 3).clamp(1, 5),
      mode: mode,
      relatedDevices: related,
    );
  }

  @override
  Future<AcDeviceState> getAcState() async {
    try {
      return await _fetchFromRooms();
    } catch (_) {
      return _fallback.getAcState();
    }
  }

  @override
  Future<AcDeviceState> setTemperature(int temperature) async {
    try {
      await _apiClient.patchJson(
        '/api/devices/$primaryDeviceId/control',
        body: {'speed': temperature.clamp(1, 5)},
      );
      return await _fetchFromRooms();
    } catch (_) {
      return _fallback.setTemperature(temperature);
    }
  }

  @override
  Future<AcDeviceState> setAcMode(AcMode mode) async {
    try {
      await _apiClient.patchJson(
        '/api/devices/$primaryDeviceId/control',
        body: {'mode': mode.name},
      );
      return await _fetchFromRooms();
    } catch (_) {
      return _fallback.setAcMode(mode);
    }
  }

  @override
  Future<AcDeviceState> setAcPower(bool isOn) async {
    try {
      await _apiClient.postJson(
        '/api/devices/$primaryDeviceId/toggle',
        body: {'isOn': isOn},
      );
      return await _fetchFromRooms();
    } catch (_) {
      return _fallback.setAcPower(isOn);
    }
  }

  @override
  Future<AcDeviceState> toggleRelatedDevice({
    required String deviceId,
    required bool isOn,
  }) async {
    try {
      await _apiClient.postJson(
        '/api/devices/$deviceId/toggle',
        body: {'isOn': isOn},
      );
      return await _fetchFromRooms();
    } catch (_) {
      return _fallback.toggleRelatedDevice(deviceId: deviceId, isOn: isOn);
    }
  }
}
