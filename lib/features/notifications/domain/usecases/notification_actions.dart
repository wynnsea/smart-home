import '../../../../core/usecase/usecase.dart';
import '../entities/notification_item.dart';
import '../repositories/notifications_repository.dart';

class AddNotification
    implements UseCase<List<NotificationItem>, NotificationItem> {
  const AddNotification(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<List<NotificationItem>> call(NotificationItem item) =>
      _repository.addNotification(item);
}

class MarkNotificationRead implements UseCase<List<NotificationItem>, String> {
  const MarkNotificationRead(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<List<NotificationItem>> call(String id) => _repository.markAsRead(id);
}

class MarkAllNotificationsRead
    implements UseCase<List<NotificationItem>, NoParams> {
  const MarkAllNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<List<NotificationItem>> call(NoParams params) =>
      _repository.markAllAsRead();
}

class RemoveNotification implements UseCase<List<NotificationItem>, String> {
  const RemoveNotification(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<List<NotificationItem>> call(String id) =>
      _repository.removeNotification(id);
}
