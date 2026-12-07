import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

abstract interface class LocalNotificationService {
  Future<void> init();
  Future<bool> requestPermission();
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  });
}

class FlutterLocalNotificationService implements LocalNotificationService {
  FlutterLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'smart_home_channel';
  static const String _channelName = 'Notifikasi Smart Home';
  static const String _channelDescription =
      'Notifikasi status perangkat dan energi rumah';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  int _nextId = 100;

  @override
  Future<void> init() async {
    if (_initialized) return;
    try {
      const androidSettings = AndroidInitializationSettings(
        '@drawable/ic_stat_wynnsea',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (error) {
      debugPrint('LocalNotificationService init skipped: $error');
    }
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    try {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        final granted = await androidPlugin.requestNotificationsPermission();
        return granted ?? true;
      }

      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (iosPlugin != null) {
        final granted = await iosPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
    } catch (error) {
      debugPrint('LocalNotificationService permission error: $error');
    }
    return true;
  }

  @override
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await requestPermission();
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@drawable/ic_stat_wynnsea',
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      final id = _nextId++;
      await _plugin.show(id, title, body, details, payload: payload);
    } catch (error) {
      debugPrint('LocalNotificationService show error: $error');
    }
  }
}

class NoOpLocalNotificationService implements LocalNotificationService {
  const NoOpLocalNotificationService();

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {}
}
