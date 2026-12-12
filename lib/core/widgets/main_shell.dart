import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../theme/app_colors.dart';
import 'app_bottom_nav.dart';
import 'liquid_glass.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<NotificationsBloc, int>(
      (bloc) => bloc.state.unreadCount,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: LiquidGlassBackground(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            for (final (index, page) in [
              HomePage(onNavigateTab: _selectTab),
              const StatisticsPage(),
              const NotificationsPage(),
              const SettingsPage(),
            ].indexed)
              // Tab tersembunyi tetap hidup (state terjaga) tetapi animasinya
              // dibekukan dan shared element-nya tidak ikut terbang, agar
              // tidak ada Hero ganda/tak terlihat saat berpindah halaman.
              HeroMode(
                enabled: index == _currentIndex,
                child: TickerMode(enabled: index == _currentIndex, child: page),
              ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        unreadNotificationCount: unreadCount,
        onTap: _selectTab,
      ),
    );
  }
}
