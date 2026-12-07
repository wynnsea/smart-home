import '../../../../core/network/api_client.dart';
import '../../domain/entities/smart_settings.dart';
import 'settings_local_datasource.dart';

class SettingsRemoteDataSource implements SettingsLocalDataSource {
  SettingsRemoteDataSource({
    required ApiClient apiClient,
    required SettingsLocalDataSource fallback,
  }) : _apiClient = apiClient,
       _fallback = fallback;

  final ApiClient _apiClient;
  final SettingsLocalDataSource _fallback;
  SmartSettings? _lastRemote;

  SmartSettings _fromJson(Map<String, dynamic> data) {
    final sceneName = (data['activeScene'] as String?) ?? 'santai';
    final scene = SmartScene.values.firstWhere(
      (s) => s.name == sceneName,
      orElse: () => SmartScene.santai,
    );

    final rawSchedules = data['schedules'] as List<dynamic>;
    final schedules = rawSchedules.map((item) {
      final s = item as Map<String, dynamic>;
      return SmartSchedule(
        id: s['id'] as String,
        title: s['title'] as String,
        timeLabel: s['timeLabel'] as String,
        description: s['description'] as String,
        isActive: s['isActive'] as bool,
      );
    }).toList();

    final rawMembers = data['members'] as List<dynamic>;
    final members = rawMembers.map((item) {
      final m = item as Map<String, dynamic>;
      return HomeMember(
        name: m['name'] as String,
        role: m['role'] as String,
        initials: m['initials'] as String,
      );
    }).toList();

    return SmartSettings(
      activeScene: scene,
      smartNotifications: data['smartNotifications'] as bool,
      autoEcoMode: data['autoEcoMode'] as bool,
      fingerprintLock: data['fingerprintLock'] as bool,
      autoSync: data['autoSync'] as bool,
      schedules: schedules,
      members: members,
    );
  }

  @override
  Future<SmartSettings> getSettings() async {
    try {
      final data = await _apiClient.getJson('/api/settings');
      final parsed = _fromJson(data);
      _lastRemote = parsed;
      return parsed;
    } catch (_) {
      return _fallback.getSettings();
    }
  }

  @override
  Future<SmartSettings> saveSettings(SmartSettings settings) async {
    try {
      final previous = _lastRemote;

      if (previous == null || previous.activeScene != settings.activeScene) {
        await _apiClient.postJson('/api/scenes/${settings.activeScene.name}');
      }

      if (previous != null) {
        for (final schedule in settings.schedules) {
          final prev = previous.schedules.where((s) => s.id == schedule.id);
          if (prev.isNotEmpty && prev.first.isActive != schedule.isActive) {
            await _apiClient.postJson(
              '/api/schedules/${schedule.id}/toggle',
              body: {'isActive': schedule.isActive},
            );
          }
        }
      }

      final data = await _apiClient.patchJson(
        '/api/settings',
        body: {
          'smartNotifications': settings.smartNotifications,
          'autoEcoMode': settings.autoEcoMode,
          'fingerprintLock': settings.fingerprintLock,
          'autoSync': settings.autoSync,
        },
      );
      final parsed = _fromJson(data);
      _lastRemote = parsed;
      return parsed;
    } catch (_) {
      return _fallback.saveSettings(settings);
    }
  }
}
