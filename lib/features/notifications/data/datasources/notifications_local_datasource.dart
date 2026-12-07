import '../../domain/entities/notification_item.dart';

abstract interface class NotificationsLocalDataSource {
  Future<List<NotificationItem>> getNotifications();
  Future<List<NotificationItem>> addNotification(NotificationItem item);
  Future<List<NotificationItem>> markAsRead(String id);
  Future<List<NotificationItem>> markAllAsRead();
  Future<List<NotificationItem>> removeNotification(String id);
}

class NotificationsLocalDataSourceImpl implements NotificationsLocalDataSource {
  NotificationsLocalDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 220),
  }) : _items = _initialItems();

  final Duration simulatedDelay;
  List<NotificationItem> _items;

  static List<NotificationItem> _initialItems() {
    return const [
      NotificationItem(
        id: 'notif-1',
        title: 'Hemat Energi 15%',
        message: 'Pemakaian listrik rumah minggu ini lebih efisien (42.6 kWh).',
        timeAgo: '5 menit lalu',
        category: NotificationCategory.energi,
        isRead: false,
      ),
      NotificationItem(
        id: 'notif-2',
        title: 'Lampu Tumblr Menyala',
        message: 'Lampu Tumblr di Kamar 1 aktif sesuai jadwal malam.',
        timeAgo: '24 menit lalu',
        category: NotificationCategory.perangkat,
        isRead: false,
      ),
      NotificationItem(
        id: 'notif-3',
        title: 'Lampu Teras 1 & 2 Aktif',
        message: 'Kedua lampu teras menyala otomatis untuk penerangan keamanan rumah.',
        timeAgo: '1 jam lalu',
        category: NotificationCategory.keamanan,
        isRead: false,
      ),
      NotificationItem(
        id: 'notif-4',
        title: 'Kipas Angin Ruang Tamu',
        message:
            'Kipas Angin Ruang Tamu dimatikan otomatis setelah ruangan kosong.',
        timeAgo: '3 jam lalu',
        category: NotificationCategory.perangkat,
        isRead: true,
      ),
      NotificationItem(
        id: 'notif-5',
        title: 'Lampu Dapur Aktif',
        message: 'Lampu Dapur menyala sejak pukul 17.45 — target harian tetap hemat.',
        timeAgo: 'Kemarin',
        category: NotificationCategory.energi,
        isRead: true,
      ),
    ];
  }

  @override
  Future<List<NotificationItem>> getNotifications() async {
    await Future<void>.delayed(simulatedDelay);
    return List<NotificationItem>.unmodifiable(_items);
  }

  @override
  Future<List<NotificationItem>> addNotification(NotificationItem item) async {
    await Future<void>.delayed(simulatedDelay);
    _items = [item, ..._items];
    return List<NotificationItem>.unmodifiable(_items);
  }

  @override
  Future<List<NotificationItem>> markAsRead(String id) async {
    await Future<void>.delayed(simulatedDelay);
    _items = _items
        .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
        .toList();
    return List<NotificationItem>.unmodifiable(_items);
  }

  @override
  Future<List<NotificationItem>> markAllAsRead() async {
    await Future<void>.delayed(simulatedDelay);
    _items = _items.map((item) => item.copyWith(isRead: true)).toList();
    return List<NotificationItem>.unmodifiable(_items);
  }

  @override
  Future<List<NotificationItem>> removeNotification(String id) async {
    await Future<void>.delayed(simulatedDelay);
    _items = _items.where((item) => item.id != id).toList();
    return List<NotificationItem>.unmodifiable(_items);
  }
}
