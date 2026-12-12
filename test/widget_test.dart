import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_home/app.dart';
import 'package:smart_home/core/animation/rolling_number.dart';
import 'package:smart_home/core/di/injection.dart';
import 'package:smart_home/core/services/local_notification_service.dart';
import 'package:smart_home/core/widgets/app_bottom_nav.dart';
import 'package:smart_home/core/widgets/app_logo.dart';
import 'package:smart_home/core/widgets/app_switch.dart';
import 'package:smart_home/core/widgets/main_shell.dart';
import 'package:smart_home/features/device_control/domain/entities/ac_state.dart';
import 'package:smart_home/features/device_control/presentation/bloc/ac_bloc.dart';
import 'package:smart_home/features/device_control/presentation/pages/device_detail_page.dart';
import 'package:smart_home/features/home/presentation/bloc/home_bloc.dart';
import 'package:smart_home/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:smart_home/features/settings/domain/entities/smart_settings.dart';
import 'package:smart_home/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:smart_home/features/statistics/domain/entities/energy_stats.dart';
import 'package:smart_home/features/statistics/presentation/bloc/statistics_bloc.dart';

/// [RollingNumber] menggambar angka per digit, jadi dicari lewat teks utuh
/// yang ditampilkannya.
Finder findRollingNumber(String text) => find.byWidgetPredicate(
  (widget) => widget is RollingNumber && widget.displayText == text,
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    await initDependencies(
      notificationService: const NoOpLocalNotificationService(),
      useRemoteApi: false,
    );
  });

  group('Alur UI Smart Home (6 Ruangan - Liquid Glass)', () {
    testWidgets(
      'Onboarding -> Beranda (6 ruangan) -> Toggle Kipas -> Detail Kipas -> Statistik -> Notifikasi Otomatis -> Pengaturan',
      (tester) async {
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const SmartHomeApp());
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.byType(AppLogo), findsOneWidget);
        expect(find.text('Smart Home'), findsOneWidget);
        expect(find.text('Kendalikan Rumah\nDengan Mudah'), findsOneWidget);
        expect(find.byIcon(Icons.fingerprint_rounded), findsOneWidget);

        // Tap tombol sidik jari dan tunggu transisi + animasi masuk selesai
        await tester.tap(find.byIcon(Icons.fingerprint_rounded));
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Halo wynnsea'), findsOneWidget);
        expect(find.text('Pemakaian Energi'), findsOneWidget);
        expect(find.text('Ruang Tamu'), findsOneWidget);
        expect(find.text('Kamar 1'), findsOneWidget);
        expect(find.text('Kipas Angin'), findsOneWidget);

        // Kipas Angin di Ruang Tamu awalnya Mati; toggle switch mengubah Mati -> Nyala
        final fanSwitch = find.byWidgetPredicate(
          (widget) =>
              widget is AppSwitch &&
              widget.semanticLabel == 'Sakelar Kipas Angin',
        );
        expect(fanSwitch, findsOneWidget);
        expect(find.text('Mati'), findsOneWidget);
        expect(find.text('Nyala'), findsOneWidget);

        await tester.tap(fanSwitch);
        await tester.pump(const Duration(milliseconds: 400));
        // Status bergulung (RollingText): teks lama hilang setelah animasinya.
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Mati'), findsNothing);
        expect(find.text('Nyala'), findsNWidgets(2));

        // Ganti tab ruangan ke Kamar 1 dan pastikan Lampu Tumblr tampil
        await tester.tap(find.text('Kamar 1'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Lampu Tumblr'), findsOneWidget);

        // Kembali ke Ruang Tamu lalu ketuk kartu Kipas Angin -> Detail Kipas
        await tester.tap(find.text('Ruang Tamu'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        await tester.tap(find.text('Kipas Angin'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(DeviceDetailPage), findsOneWidget);
        expect(find.text('Kecepatan Kipas'), findsOneWidget);
        expect(findRollingNumber('Level 3'), findsOneWidget);
        expect(find.text('Otomatis'), findsOneWidget);
        expect(find.text('Ayun'), findsOneWidget);

        await tester.tap(find.text('Ayun'));
        await tester.pump(const Duration(milliseconds: 350));

        // Kembali ke Beranda
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Halo wynnsea'), findsOneWidget);

        // Tab Statistik Energi
        await tester.tap(
          find.descendant(
            of: find.byType(AppBottomNav),
            matching: find.byIcon(Icons.bar_chart_rounded),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Statistik Energi'), findsOneWidget);
        await tester.tap(find.text('Bulan Ini'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(findRollingNumber('172.5'), findsOneWidget);

        // Tab Notifikasi: pastikan notifikasi otomatis dari toggle Kipas muncul
        await tester.tap(
          find.descendant(
            of: find.byType(AppBottomNav),
            matching: find.byIcon(Icons.notifications_none_rounded),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Notifikasi'), findsOneWidget);
        expect(find.text('Kipas Angin Dinyalakan'), findsOneWidget);

        expect(find.text('Tandai dibaca'), findsOneWidget);
        await tester.tap(find.text('Tandai dibaca'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Semua notifikasi sudah dibaca'), findsOneWidget);

        // Tab Pengaturan
        await tester.tap(
          find.descendant(
            of: find.byType(AppBottomNav),
            matching: find.byIcon(Icons.tune_rounded),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Pengaturan'), findsOneWidget);
        expect(find.text('wynnsea@smarthome.id'), findsOneWidget);
        await tester.tap(find.text('Mode Pergi'));
        await tester.pump(const Duration(milliseconds: 400));
      },
    );

    for (final widthDp in [360.0, 412.0]) {
      testWidgets(
        'Tidak ada overflow pada lebar ${widthDp.toInt()} dp dengan text scale 1.3 di semua layar',
        (tester) async {
          const dpr = 3.0;
          tester.view.physicalSize = Size(widthDp * dpr, 740 * dpr);
          tester.view.devicePixelRatio = dpr;
          addTearDown(tester.view.reset);

          Widget wrapScaled(Widget app) => MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              textScaler: TextScaler.linear(1.3),
            ),
            child: app,
          );

          // 1. Onboarding
          await tester.pumpWidget(wrapScaled(const SmartHomeApp()));
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);

          // 2. Beranda, Statistik, Notifikasi, Pengaturan
          for (var tab = 0; tab < 4; tab++) {
            await tester.pumpWidget(
              wrapScaled(SmartHomeApp(home: MainShell(initialIndex: tab))),
            );
            await tester.pump(const Duration(seconds: 1));
            expect(tester.takeException(), isNull);
          }

          // 3. Detail Kipas
          await tester.pumpWidget(
            wrapScaled(
              const SmartHomeApp(
                home: DeviceDetailPage(
                  deviceId: 'rt-kipas',
                  deviceName: 'Kipas Angin',
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          expect(findRollingNumber('Level 3'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('Unit Test BLoC', () {
    test('HomeBloc: memuat 6 ruangan dan HomeDeviceToggled mengubah status kipas secara optimistis', () async {
      await initDependencies(
        simulatedDelay: Duration.zero,
        notificationService: const NoOpLocalNotificationService(),
        useRemoteApi: false,
      );
      final bloc = sl<HomeBloc>();
      addTearDown(bloc.close);

      bloc.add(const HomeStarted());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<HomeState>(
            (s) =>
                s.status == HomeStatus.loaded &&
                s.userProfile?.name == 'wynnsea' &&
                s.rooms.length == 6,
          ),
        ),
      );

      bloc.add(
        const HomeDeviceToggled(
          roomId: 'ruang-tamu',
          deviceId: 'rt-kipas',
          isOn: true,
        ),
      );

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<HomeState>((s) {
            final kipas = s.rooms.first.devices.firstWhere(
              (d) => d.id == 'rt-kipas',
            );
            return kipas.isOn;
          }),
        ),
      );
    });

    test(
      'AcBloc: ubah level kipas (1..5), mode, dan power memperbarui state',
      () async {
        await initDependencies(
          simulatedDelay: Duration.zero,
          notificationService: const NoOpLocalNotificationService(),
          useRemoteApi: false,
        );
        final bloc = sl<AcBloc>();
        addTearDown(bloc.close);

        bloc.add(const AcStarted());
        await expectLater(
          bloc.stream,
          emitsThrough(predicate<AcState>((s) => s.status == AcStatus.loaded)),
        );

        bloc.add(const AcTemperatureChanged(5));
        bloc.add(const AcModeSelected(AcMode.ayun));
        bloc.add(const AcPowerToggled(false));

        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<AcState>(
              (s) => s.suhu == 5 && s.mode == AcMode.ayun && !s.isOn,
            ),
          ),
        );
      },
    );

    test(
      'StatisticsBloc, NotificationsBloc, dan SettingsBloc merespons event',
      () async {
        await initDependencies(
          simulatedDelay: Duration.zero,
          notificationService: const NoOpLocalNotificationService(),
          useRemoteApi: false,
        );

        final statsBloc = sl<StatisticsBloc>();
        final notifBloc = sl<NotificationsBloc>();
        final settingsBloc = sl<SettingsBloc>();
        addTearDown(() async {
          await statsBloc.close();
          await notifBloc.close();
          await settingsBloc.close();
        });

        statsBloc.add(const StatisticsStarted());
        await expectLater(
          statsBloc.stream,
          emitsThrough(
            predicate<StatisticsState>(
              (s) => s.status == StatisticsStatus.loaded,
            ),
          ),
        );
        statsBloc.add(const StatisticsPeriodChanged(StatsPeriod.bulan));
        await expectLater(
          statsBloc.stream,
          emitsThrough(
            predicate<StatisticsState>(
              (s) =>
                  s.period == StatsPeriod.bulan &&
                  s.stats?.totalKwh == 172.5 &&
                  s.stats?.roomBreakdowns.length == 6,
            ),
          ),
        );

        notifBloc.add(const NotificationsStarted());
        await expectLater(
          notifBloc.stream,
          emitsThrough(predicate<NotificationsState>((s) => s.unreadCount > 0)),
        );
        notifBloc.add(const NotificationsAllReadRequested());
        await expectLater(
          notifBloc.stream,
          emitsThrough(
            predicate<NotificationsState>((s) => s.unreadCount == 0),
          ),
        );

        settingsBloc.add(const SettingsStarted());
        await expectLater(
          settingsBloc.stream,
          emitsThrough(
            predicate<SettingsState>((s) => s.status == SettingsStatus.loaded),
          ),
        );
        settingsBloc.add(const SettingsSceneSelected(SmartScene.tidur));
        await expectLater(
          settingsBloc.stream,
          emitsThrough(
            predicate<SettingsState>(
              (s) => s.settings?.activeScene == SmartScene.tidur,
            ),
          ),
        );
      },
    );
  });
}
