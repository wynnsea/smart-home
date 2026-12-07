import 'package:equatable/equatable.dart';

enum NotificationCategory { semua, keamanan, energi, perangkat }

class NotificationItem extends Equatable {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.category,
    required this.isRead,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final NotificationCategory category;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      category: category,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  List<Object?> get props => [id, title, message, timeAgo, category, isRead];
}
