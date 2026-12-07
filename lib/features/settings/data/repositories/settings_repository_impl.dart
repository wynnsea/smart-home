import '../../domain/entities/smart_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Future<SmartSettings> getSettings() => _localDataSource.getSettings();

  @override
  Future<SmartSettings> saveSettings(SmartSettings settings) =>
      _localDataSource.saveSettings(settings);
}
