import '../../domain/entities/energy_usage.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/user_profile.dart';
import '../models/device_model.dart';

abstract interface class HomeLocalDataSource {
  Future<List<Room>> getRooms();
  Future<EnergyUsage> getEnergyUsage();
  Future<UserProfile> getUserProfile();
  Future<DeviceModel> toggleDevice({
    required String roomId,
    required String deviceId,
    required bool isOn,
  });
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  HomeLocalDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 300),
  }) {
    _roomsJson = _initialRoomsJson();
  }

  final Duration simulatedDelay;
  late List<Map<String, dynamic>> _roomsJson;

  static List<Map<String, dynamic>> _initialRoomsJson() {
    return [
      {
        'id': 'ruang-tamu',
        'nama': 'Ruang Tamu',
        'devices': <Map<String, dynamic>>[
          {
            'id': 'rt-lampu',
            'nama': 'Lampu',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': true,
            'favorit': true,
          },
          {
            'id': 'rt-kipas',
            'nama': 'Kipas Angin',
            'jumlah': '1 perangkat',
            'type': 'kipas',
            'isOn': false,
            'favorit': false,
          },
        ],
      },
      {
        'id': 'kamar-1',
        'nama': 'Kamar 1',
        'devices': <Map<String, dynamic>>[
          {
            'id': 'k1-lampu',
            'nama': 'Lampu',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': true,
            'favorit': true,
          },
          {
            'id': 'k1-tumblr',
            'nama': 'Lampu Tumblr',
            'jumlah': '1 lampu',
            'type': 'lampuTumblr',
            'isOn': true,
            'favorit': true,
          },
          {
            'id': 'k1-kipas',
            'nama': 'Kipas Angin',
            'jumlah': '1 perangkat',
            'type': 'kipas',
            'isOn': false,
            'favorit': false,
          },
        ],
      },
      {
        'id': 'kamar-2',
        'nama': 'Kamar 2',
        'devices': <Map<String, dynamic>>[
          {
            'id': 'k2-lampu',
            'nama': 'Lampu',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': false,
            'favorit': false,
          },
          {
            'id': 'k2-kipas',
            'nama': 'Kipas Angin',
            'jumlah': '1 perangkat',
            'type': 'kipas',
            'isOn': false,
            'favorit': false,
          },
        ],
      },
      {
        'id': 'teras',
        'nama': 'Teras',
        'devices': <Map<String, dynamic>>[
          {
            'id': 'tr-lampu-1',
            'nama': 'Lampu Teras 1',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': true,
            'favorit': false,
          },
          {
            'id': 'tr-lampu-2',
            'nama': 'Lampu Teras 2',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': true,
            'favorit': false,
          },
        ],
      },
      {
        'id': 'dapur',
        'nama': 'Dapur',
        'devices': <Map<String, dynamic>>[
          {
            'id': 'dp-lampu',
            'nama': 'Lampu Dapur',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': true,
            'favorit': false,
          },
        ],
      },
      {
        'id': 'kamar-mandi',
        'nama': 'Kamar Mandi',
        'devices': <Map<String, dynamic>>[
          {
            'id': 'km-lampu',
            'nama': 'Lampu Kamar Mandi',
            'jumlah': '1 lampu',
            'type': 'lampu',
            'isOn': false,
            'favorit': false,
          },
        ],
      },
    ];
  }

  @override
  Future<List<Room>> getRooms() async {
    await Future<void>.delayed(simulatedDelay);
    return _roomsJson.map((roomMap) {
      final deviceMaps = (roomMap['devices'] as List<Map<String, dynamic>>);
      final devices = deviceMaps.map(DeviceModel.fromJson).toList();
      return Room(
        id: roomMap['id'] as String,
        nama: roomMap['nama'] as String,
        devices: devices,
      );
    }).toList();
  }

  @override
  Future<EnergyUsage> getEnergyUsage() async {
    await Future<void>.delayed(simulatedDelay);
    return EnergyUsage(
      date: DateTime.now(),
      kwh: 42.6,
      comparisonText: '15% lebih rendah dari kemarin',
    );
  }

  @override
  Future<UserProfile> getUserProfile() async {
    await Future<void>.delayed(simulatedDelay);
    return const UserProfile(name: 'wynnsea', initials: 'W');
  }

  @override
  Future<DeviceModel> toggleDevice({
    required String roomId,
    required String deviceId,
    required bool isOn,
  }) async {
    await Future<void>.delayed(simulatedDelay);
    for (final roomMap in _roomsJson) {
      if (roomMap['id'] != roomId) continue;
      final devices = roomMap['devices'] as List<Map<String, dynamic>>;
      for (var i = 0; i < devices.length; i++) {
        if (devices[i]['id'] == deviceId) {
          final updated = DeviceModel.fromJson(devices[i]).copyWith(isOn: isOn);
          devices[i] = updated.toJson();
          return updated;
        }
      }
    }
    throw StateError('Perangkat $deviceId tidak ditemukan di ruangan $roomId');
  }
}
