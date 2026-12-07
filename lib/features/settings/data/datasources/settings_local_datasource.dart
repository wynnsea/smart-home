import '../../domain/entities/smart_settings.dart';

abstract interface class SettingsLocalDataSource {
  Future<SmartSettings> getSettings();
  Future<SmartSettings> saveSettings(SmartSettings settings);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  SettingsLocalDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 220),
  }) : _settings = _initialSettings();

  final Duration simulatedDelay;
  SmartSettings _settings;

  static SmartSettings _initialSettings() {
    return const SmartSettings(
      activeScene: SmartScene.santai,
      smartNotifications: true,
      autoEcoMode: true,
      fingerprintLock: true,
      autoSync: true,
      schedules: [
        SmartSchedule(
          id: 'sch-1',
          title: 'Matikan Lampu Teras',
          timeLabel: '06.00',
          description: 'Matikan Lampu Teras 1 & 2 otomatis saat pagi',
          isActive: true,
        ),
        SmartSchedule(
          id: 'sch-2',
          title: 'Nyalakan Lampu Teras',
          timeLabel: '18.00',
          description: 'Nyalakan Lampu Teras 1 & 2 saat matahari terbenam',
          isActive: true,
        ),
        SmartSchedule(
          id: 'sch-3',
          title: 'Mode Tidur Kamar 1',
          timeLabel: '22.30',
          description: 'Nyalakan Lampu Tumblr & Kipas Angin level tenang',
          isActive: false,
        ),
      ],
      members: [
        HomeMember(name: 'wynnsea', role: 'Pemilik Rumah', initials: 'W'),
        HomeMember(name: 'Nadia', role: 'Anggota Keluarga', initials: 'N'),
        HomeMember(name: 'Raka', role: 'Akses Tamu', initials: 'R'),
      ],
    );
  }

  @override
  Future<SmartSettings> getSettings() async {
    await Future<void>.delayed(simulatedDelay);
    return _settings;
  }

  @override
  Future<SmartSettings> saveSettings(SmartSettings settings) async {
    await Future<void>.delayed(simulatedDelay);
    _settings = settings;
    return _settings;
  }
}
