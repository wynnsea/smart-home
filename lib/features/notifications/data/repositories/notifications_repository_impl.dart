import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_local_datasource.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._localDataSource);

  final NotificationsLocalDataSource _localDataSource;

  @override
  Future<List<NotificationItem>> getNotifications() =>
      _localDataSource.getNotifications();

  @override
  Future<List<NotificationItem>> addNotification(NotificationItem item) =>
      _localDataSource.addNotification(item);

  @override
  Future<List<NotificationItem>> markAsRead(String id) =>
      _localDataSource.markAsRead(id);

  @override
  Future<List<NotificationItem>> markAllAsRead() =>
      _localDataSource.markAllAsRead();

  @override
  Future<List<NotificationItem>> removeNotification(String id) =>
      _localDataSource.removeNotification(id);
}
