import '../../../../core/usecase/usecase.dart';
import '../entities/smart_settings.dart';
import '../repositories/settings_repository.dart';

class GetSmartSettings implements UseCase<SmartSettings, NoParams> {
  const GetSmartSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<SmartSettings> call(NoParams params) => _repository.getSettings();
}

class SaveSmartSettings implements UseCase<SmartSettings, SmartSettings> {
  const SaveSmartSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<SmartSettings> call(SmartSettings params) =>
      _repository.saveSettings(params);
}
