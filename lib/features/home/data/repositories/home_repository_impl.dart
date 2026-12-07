import '../../domain/entities/device.dart';
import '../../domain/entities/energy_usage.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._localDataSource);

  final HomeLocalDataSource _localDataSource;

  @override
  Future<List<Room>> getRooms() => _localDataSource.getRooms();

  @override
  Future<EnergyUsage> getEnergyUsage() => _localDataSource.getEnergyUsage();

  @override
  Future<UserProfile> getUserProfile() => _localDataSource.getUserProfile();

  @override
  Future<Device> toggleDevice({
    required String roomId,
    required String deviceId,
    required bool isOn,
  }) {
    return _localDataSource.toggleDevice(
      roomId: roomId,
      deviceId: deviceId,
      isOn: isOn,
    );
  }
}
