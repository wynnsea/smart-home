import '../../../../core/network/api_client.dart';
import '../../domain/entities/energy_usage.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/user_profile.dart';
import '../models/device_model.dart';
import 'home_local_datasource.dart';

class HomeRemoteDataSource implements HomeLocalDataSource {
  const HomeRemoteDataSource({
    required ApiClient apiClient,
    required HomeLocalDataSource fallback,
  }) : _apiClient = apiClient,
       _fallback = fallback;

  final ApiClient _apiClient;
  final HomeLocalDataSource _fallback;

  @override
  Future<List<Room>> getRooms() async {
    try {
      final data = await _apiClient.getJson('/api/rooms');
      final rawRooms = data['rooms'] as List<dynamic>;
      return rawRooms.map((item) {
        final roomMap = item as Map<String, dynamic>;
        final rawDevices = roomMap['devices'] as List<dynamic>;
        final devices = rawDevices
            .map((d) => DeviceModel.fromJson(d as Map<String, dynamic>))
            .toList();
        return Room(
          id: roomMap['id'] as String,
          nama: roomMap['nama'] as String,
          devices: devices,
        );
      }).toList();
    } catch (_) {
      return _fallback.getRooms();
    }
  }

  @override
  Future<EnergyUsage> getEnergyUsage() async {
    try {
      final data = await _apiClient.getJson('/api/energy');
      final parsedDate =
          DateTime.tryParse((data['date'] as String?) ?? '')?.toLocal() ??
          DateTime.now();
      return EnergyUsage(
        date: parsedDate,
        kwh: (data['kwh'] as num).toDouble(),
        comparisonText: data['comparisonText'] as String,
      );
    } catch (_) {
      return _fallback.getEnergyUsage();
    }
  }

  @override
  Future<UserProfile> getUserProfile() async {
    try {
      final data = await _apiClient.getJson('/api/profile');
      return UserProfile(
        name: data['name'] as String,
        initials: data['initials'] as String,
      );
    } catch (_) {
      return _fallback.getUserProfile();
    }
  }

  @override
  Future<DeviceModel> toggleDevice({
    required String roomId,
    required String deviceId,
    required bool isOn,
  }) async {
    try {
      final data = await _apiClient.postJson(
        '/api/devices/$deviceId/toggle',
        body: {'isOn': isOn},
      );
      return DeviceModel.fromJson(data);
    } catch (_) {
      return _fallback.toggleDevice(
        roomId: roomId,
        deviceId: deviceId,
        isOn: isOn,
      );
    }
  }
}
