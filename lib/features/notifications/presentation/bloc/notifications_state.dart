part of 'notifications_bloc.dart';

enum NotificationsStatus { initial, loading, loaded, failure }

final class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.selectedCategory = NotificationCategory.semua,
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<NotificationItem> items;
  final NotificationCategory selectedCategory;
  final String? errorMessage;

  int get unreadCount => items.where((item) => !item.isRead).length;

  List<NotificationItem> get filteredItems {
    if (selectedCategory == NotificationCategory.semua) return items;
    return items.where((item) => item.category == selectedCategory).toList();
  }

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationItem>? items,
    NotificationCategory? selectedCategory,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, selectedCategory, errorMessage];
}
