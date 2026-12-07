import 'package:get_it/get_it.dart';

import '../network/api_client.dart';
import '../services/local_notification_service.dart';
import '../../features/device_control/data/datasources/device_control_local_datasource.dart';
import '../../features/device_control/data/datasources/device_control_remote_datasource.dart';
import '../../features/device_control/data/repositories/device_control_repository_impl.dart';
import '../../features/device_control/domain/repositories/device_control_repository.dart';
import '../../features/device_control/domain/usecases/get_ac_state.dart';
import '../../features/device_control/domain/usecases/set_ac_mode.dart';
import '../../features/device_control/domain/usecases/set_ac_power.dart';
import '../../features/device_control/domain/usecases/set_temperature.dart';
import '../../features/device_control/domain/usecases/toggle_related_device.dart';
import '../../features/device_control/presentation/bloc/ac_bloc.dart';
import '../../features/home/data/datasources/home_local_datasource.dart';
import '../../features/home/data/datasources/home_remote_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_energy_usage.dart';
import '../../features/home/domain/usecases/get_rooms.dart';
import '../../features/home/domain/usecases/get_user_profile.dart';
import '../../features/home/domain/usecases/toggle_device.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/notifications/data/datasources/notifications_local_datasource.dart';
import '../../features/notifications/data/datasources/notifications_remote_datasource.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/get_notifications.dart';
import '../../features/notifications/domain/usecases/notification_actions.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/settings/data/datasources/settings_remote_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/statistics/data/datasources/statistics_local_datasource.dart';
import '../../features/statistics/data/datasources/statistics_remote_datasource.dart';
import '../../features/statistics/data/repositories/statistics_repository_impl.dart';
import '../../features/statistics/domain/repositories/statistics_repository.dart';
import '../../features/statistics/domain/usecases/get_energy_stats.dart';
import '../../features/statistics/presentation/bloc/statistics_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies({
  Duration simulatedDelay = const Duration(milliseconds: 300),
  LocalNotificationService? notificationService,
  bool useRemoteApi = true,
}) async {
  await sl.reset();

  // Services & Network
  sl.registerLazySingleton<ApiClient>(ApiClient.new);
  sl.registerLazySingleton<LocalNotificationService>(
    () => notificationService ?? FlutterLocalNotificationService(),
  );

  // Data sources
  sl.registerLazySingleton<HomeLocalDataSource>(() {
    final local = HomeLocalDataSourceImpl(simulatedDelay: simulatedDelay);
    if (!useRemoteApi) return local;
    return HomeRemoteDataSource(apiClient: sl<ApiClient>(), fallback: local);
  });
  sl.registerLazySingleton<DeviceControlLocalDataSource>(() {
    final local = DeviceControlLocalDataSourceImpl(
      simulatedDelay: simulatedDelay,
    );
    if (!useRemoteApi) return local;
    return DeviceControlRemoteDataSource(
      apiClient: sl<ApiClient>(),
      fallback: local,
    );
  });
  sl.registerLazySingleton<StatisticsLocalDataSource>(() {
    final local = StatisticsLocalDataSourceImpl(simulatedDelay: simulatedDelay);
    if (!useRemoteApi) return local;
    return StatisticsRemoteDataSource(
      apiClient: sl<ApiClient>(),
      fallback: local,
    );
  });
  sl.registerLazySingleton<NotificationsLocalDataSource>(() {
    final local = NotificationsLocalDataSourceImpl(
      simulatedDelay: simulatedDelay,
    );
    if (!useRemoteApi) return local;
    return NotificationsRemoteDataSource(
      apiClient: sl<ApiClient>(),
      fallback: local,
    );
  });
  sl.registerLazySingleton<SettingsLocalDataSource>(() {
    final local = SettingsLocalDataSourceImpl(simulatedDelay: simulatedDelay);
    if (!useRemoteApi) return local;
    return SettingsRemoteDataSource(
      apiClient: sl<ApiClient>(),
      fallback: local,
    );
  });

  // Repositories
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sl<HomeLocalDataSource>()),
  );
  sl.registerLazySingleton<DeviceControlRepository>(
    () => DeviceControlRepositoryImpl(sl<DeviceControlLocalDataSource>()),
  );
  sl.registerLazySingleton<StatisticsRepository>(
    () => StatisticsRepositoryImpl(sl<StatisticsLocalDataSource>()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl<NotificationsLocalDataSource>()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
  );

  // Use cases - Home
  sl.registerLazySingleton(() => GetRooms(sl<HomeRepository>()));
  sl.registerLazySingleton(() => GetEnergyUsage(sl<HomeRepository>()));
  sl.registerLazySingleton(() => GetUserProfile(sl<HomeRepository>()));
  sl.registerLazySingleton(() => ToggleDevice(sl<HomeRepository>()));

  // Use cases - Device Control
  sl.registerLazySingleton(() => GetAcState(sl<DeviceControlRepository>()));
  sl.registerLazySingleton(() => SetTemperature(sl<DeviceControlRepository>()));
  sl.registerLazySingleton(() => SetAcMode(sl<DeviceControlRepository>()));
  sl.registerLazySingleton(() => SetAcPower(sl<DeviceControlRepository>()));
  sl.registerLazySingleton(
    () => ToggleRelatedDevice(sl<DeviceControlRepository>()),
  );

  // Use cases - Statistics
  sl.registerLazySingleton(() => GetEnergyStats(sl<StatisticsRepository>()));

  // Use cases - Notifications
  sl.registerLazySingleton(
    () => GetNotifications(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton(
    () => AddNotification(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton(
    () => MarkNotificationRead(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton(
    () => MarkAllNotificationsRead(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton(
    () => RemoveNotification(sl<NotificationsRepository>()),
  );

  // Use cases - Settings
  sl.registerLazySingleton(() => GetSmartSettings(sl<SettingsRepository>()));
  sl.registerLazySingleton(() => SaveSmartSettings(sl<SettingsRepository>()));

  // BLoCs
  sl.registerFactory(
    () => HomeBloc(
      getRooms: sl<GetRooms>(),
      getEnergyUsage: sl<GetEnergyUsage>(),
      getUserProfile: sl<GetUserProfile>(),
      toggleDevice: sl<ToggleDevice>(),
    ),
  );
  sl.registerFactory(
    () => AcBloc(
      getAcState: sl<GetAcState>(),
      setTemperature: sl<SetTemperature>(),
      setAcMode: sl<SetAcMode>(),
      setAcPower: sl<SetAcPower>(),
      toggleRelatedDevice: sl<ToggleRelatedDevice>(),
    ),
  );
  sl.registerFactory(
    () => StatisticsBloc(getEnergyStats: sl<GetEnergyStats>()),
  );
  sl.registerFactory(
    () => NotificationsBloc(
      getNotifications: sl<GetNotifications>(),
      addNotification: sl<AddNotification>(),
      markRead: sl<MarkNotificationRead>(),
      markAllRead: sl<MarkAllNotificationsRead>(),
      removeNotification: sl<RemoveNotification>(),
      notificationService: sl<LocalNotificationService>(),
    ),
  );
  sl.registerFactory(
    () => SettingsBloc(
      getSettings: sl<GetSmartSettings>(),
      saveSettings: sl<SaveSmartSettings>(),
    ),
  );
}
