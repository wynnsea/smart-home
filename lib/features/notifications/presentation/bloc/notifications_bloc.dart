import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/local_notification_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/notification_actions.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc({
    required this._getNotifications,
    required this._addNotification,
    required this._markRead,
    required this._markAllRead,
    required this._removeNotification,
    required this._notificationService,
  }) : super(const NotificationsState()) {
    on<NotificationsStarted>(_onStarted);
    on<NotificationsCategorySelected>(_onCategorySelected);
    on<NotificationReadRequested>(_onReadRequested);
    on<NotificationsAllReadRequested>(_onAllReadRequested);
    on<NotificationRemoved>(_onRemoved);
    on<NotificationTestRequested>(_onTestRequested);
  }

  final GetNotifications _getNotifications;
  final AddNotification _addNotification;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAllRead;
  final RemoveNotification _removeNotification;
  final LocalNotificationService _notificationService;
  int _testCounter = 1;

  Future<void> _onStarted(
    NotificationsStarted event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    try {
      final items = await _getNotifications(const NoParams());
      emit(state.copyWith(status: NotificationsStatus.loaded, items: items));
    } catch (error) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onCategorySelected(
    NotificationsCategorySelected event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  Future<void> _onReadRequested(
    NotificationReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final optimistic = state.items
        .map((item) => item.id == event.id ? item.copyWith(isRead: true) : item)
        .toList();
    emit(state.copyWith(items: optimistic));
    await _markRead(event.id);
  }

  Future<void> _onAllReadRequested(
    NotificationsAllReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final optimistic = state.items
        .map((item) => item.copyWith(isRead: true))
        .toList();
    emit(state.copyWith(items: optimistic));
    await _markAllRead(const NoParams());
  }

  Future<void> _onRemoved(
    NotificationRemoved event,
    Emitter<NotificationsState> emit,
  ) async {
    final optimistic = state.items
        .where((item) => item.id != event.id)
        .toList();
    emit(state.copyWith(items: optimistic));
    await _removeNotification(event.id);
  }

  Future<void> _onTestRequested(
    NotificationTestRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final title = event.title ?? 'Pembaruan Perangkat';
    final message =
        event.message ?? 'Perangkat rumah pintar telah diperbarui.';
    final item = NotificationItem(
      id: 'notif-test-${_testCounter++}',
      title: title,
      message: message,
      timeAgo: 'Baru saja',
      category: event.category,
      isRead: false,
    );

    emit(state.copyWith(items: [item, ...state.items]));
    await _addNotification(item);
    await _notificationService.showNotification(
      title: title,
      body: message,
      payload: item.id,
    );
  }
}
