part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => const [];
}

final class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted();
}

final class NotificationsCategorySelected extends NotificationsEvent {
  const NotificationsCategorySelected(this.category);

  final NotificationCategory category;

  @override
  List<Object?> get props => [category];
}

final class NotificationReadRequested extends NotificationsEvent {
  const NotificationReadRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class NotificationsAllReadRequested extends NotificationsEvent {
  const NotificationsAllReadRequested();
}

final class NotificationRemoved extends NotificationsEvent {
  const NotificationRemoved(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class NotificationTestRequested extends NotificationsEvent {
  const NotificationTestRequested({
    this.title,
    this.message,
    this.category = NotificationCategory.perangkat,
  });

  final String? title;
  final String? message;
  final NotificationCategory category;

  @override
  List<Object?> get props => [title, message, category];
}
