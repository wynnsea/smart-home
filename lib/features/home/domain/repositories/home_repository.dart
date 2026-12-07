import '../entities/device.dart';
import '../entities/energy_usage.dart';
import '../entities/room.dart';
import '../entities/user_profile.dart';

abstract interface class HomeRepository {
  Future<List<Room>> getRooms();
  Future<EnergyUsage> getEnergyUsage();
  Future<UserProfile> getUserProfile();
  Future<Device> toggleDevice({
    required String roomId,
    required String deviceId,
    required bool isOn,
  });
}
