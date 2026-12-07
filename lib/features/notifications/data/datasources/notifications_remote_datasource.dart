import '../../../../core/network/api_client.dart';
import '../../domain/entities/notification_item.dart';
import 'notifications_local_datasource.dart';

class NotificationsRemoteDataSource implements NotificationsLocalDataSource {
  const NotificationsRemoteDataSource({
    required ApiClient apiClient,
    required NotificationsLocalDataSource fallback,
  }) : _apiClient = apiClient,
       _fallback = fallback;

  final ApiClient _apiClient;
  final NotificationsLocalDataSource _fallback;

  NotificationItem _fromJson(Map<String, dynamic> json) {
    final categoryName = (json['category'] as String?) ?? 'perangkat';
    final category = NotificationCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => NotificationCategory.perangkat,
    );
    return NotificationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      timeAgo: json['timeAgo'] as String,
      category: category,
      isRead: json['isRead'] as bool,
    );
  }

  @override
  Future<List<NotificationItem>> getNotifications() async {
    try {
      final data = await _apiClient.getJson('/api/notifications');
      final raw = data['notifications'] as List<dynamic>;
      return raw
          .map((item) => _fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _fallback.getNotifications();
    }
  }

  @override
  Future<List<NotificationItem>> addNotification(NotificationItem item) {
    return _fallback.addNotification(item);
  }

  @override
  Future<List<NotificationItem>> markAsRead(String id) async {
    try {
      await _apiClient.postJson('/api/notifications/$id/read');
      return await getNotifications();
    } catch (_) {
      return _fallback.markAsRead(id);
    }
  }

  @override
  Future<List<NotificationItem>> markAllAsRead() async {
    try {
      await _apiClient.postJson('/api/notifications/read-all');
      return await getNotifications();
    } catch (_) {
      return _fallback.markAllAsRead();
    }
  }

  @override
  Future<List<NotificationItem>> removeNotification(String id) async {
    try {
      await _apiClient.deleteJson('/api/notifications/$id');
      return await getNotifications();
    } catch (_) {
      return _fallback.removeNotification(id);
    }
  }
}
