import '../entities/notification_item.dart';

abstract interface class NotificationsRepository {
  Future<List<NotificationItem>> getNotifications();
  Future<List<NotificationItem>> addNotification(NotificationItem item);
  Future<List<NotificationItem>> markAsRead(String id);
  Future<List<NotificationItem>> markAllAsRead();
  Future<List<NotificationItem>> removeNotification(String id);
}
