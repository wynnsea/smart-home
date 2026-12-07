import '../../../../core/usecase/usecase.dart';
import '../entities/notification_item.dart';
import '../repositories/notifications_repository.dart';

class GetNotifications implements UseCase<List<NotificationItem>, NoParams> {
  const GetNotifications(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<List<NotificationItem>> call(NoParams params) =>
      _repository.getNotifications();
}
