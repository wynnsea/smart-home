import '../entities/smart_settings.dart';

abstract interface class SettingsRepository {
  Future<SmartSettings> getSettings();
  Future<SmartSettings> saveSettings(SmartSettings settings);
}
