import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/animation/reduced_motion.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/device_control/presentation/bloc/ac_bloc.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/notifications/presentation/bloc/notifications_bloc.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/statistics/presentation/bloc/statistics_bloc.dart';

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>(
          lazy: false,
          create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
        ),
        BlocProvider<AcBloc>(
          lazy: false,
          create: (_) => sl<AcBloc>()..add(const AcStarted()),
        ),
        BlocProvider<StatisticsBloc>(
          lazy: false,
          create: (_) => sl<StatisticsBloc>()..add(const StatisticsStarted()),
        ),
        BlocProvider<NotificationsBloc>(
          lazy: false,
          create: (_) =>
              sl<NotificationsBloc>()..add(const NotificationsStarted()),
        ),
        BlocProvider<SettingsBloc>(
          lazy: false,
          create: (_) => sl<SettingsBloc>()..add(const SettingsStarted()),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Home',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Gabungkan pengaturan reduced motion sistem dengan pilihan di
        // aplikasi; berlaku untuk semua halaman, dialog, dan bottom sheet.
        builder: (context, child) =>
            BlocSelector<SettingsBloc, SettingsState, bool>(
              selector: (state) => state.reduceMotion,
              builder: (context, reduceMotion) => ReducedMotionScope(
                userReduced: reduceMotion,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
        home: home ?? const OnboardingPage(),
      ),
    );
  }
}
