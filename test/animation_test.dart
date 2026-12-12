import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_home/app.dart';
import 'package:smart_home/core/animation/animated_presence.dart';
import 'package:smart_home/core/animation/morph_button.dart';
import 'package:smart_home/core/animation/motion.dart';
import 'package:smart_home/core/animation/rolling_number.dart';
import 'package:smart_home/core/animation/shared_element.dart';
import 'package:smart_home/core/animation/spring.dart';
import 'package:smart_home/core/animation/stagger.dart';
import 'package:smart_home/core/di/injection.dart';
import 'package:smart_home/core/services/local_notification_service.dart';
import 'package:smart_home/core/widgets/app_switch.dart';
import 'package:smart_home/core/widgets/main_shell.dart';

/// Lingkungan minimal untuk widget animasi: arah teks + preferensi gerak.
Widget _host(Widget child, {bool reduced = false}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('RollingNumber', () {
    testWidgets('digit bergulung, kolom yang hilang keluar setelah animasi', (
      tester,
    ) async {
      Widget number(num value, {bool reduced = false}) => _host(
        RollingNumber(value: value, groupSeparator: '.'),
        reduced: reduced,
      );

      await tester.pumpWidget(number(1200));
      expect(find.bySemanticsLabel('1.200'), findsOneWidget);
      expect(find.text('9'), findsNothing);

      await tester.pumpWidget(number(950));
      expect(find.bySemanticsLabel('950'), findsOneWidget);
      // Sedang bergulung: strip digit 9 0 1 … 9 0 ikut digambar.
      expect(find.text('9'), findsWidgets);
      // Pemisah ribuan masih ada selama animasi keluarnya.
      expect(find.text('.'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text('.'), findsNothing);
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('reduced motion: angka langsung berganti tanpa gulungan', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const RollingNumber(value: 1200, groupSeparator: '.'),
          reduced: true,
        ),
      );
      await tester.pumpWidget(
        _host(
          const RollingNumber(value: 950, groupSeparator: '.'),
          reduced: true,
        ),
      );
      await tester.pump();
      expect(find.text('9'), findsOneWidget);
      expect(find.text('.'), findsNothing);
    });

    test('format memakai pemisah ribuan dan desimal', () {
      expect(RollingNumber.format(258750, groupSeparator: '.'), '258.750');
      expect(RollingNumber.format(172.5, fractionDigits: 1), '172.5');
      expect(
        const RollingNumber(value: 3, prefix: 'Level ').displayText,
        'Level 3',
      );
    });
  });

  group('SpringBuilder', () {
    testWidgets('bergerak bertahap ke target, langsung saat reduced', (
      tester,
    ) async {
      late double seen;
      Widget spring(double value, {bool reduced = false}) => _host(
        SpringBuilder(
          value: value,
          spring: MotionSprings.snappy,
          builder: (context, v, _) {
            seen = v;
            return const SizedBox();
          },
        ),
        reduced: reduced,
      );

      await tester.pumpWidget(spring(0));
      await tester.pumpWidget(spring(100));
      await tester.pump(const Duration(milliseconds: 60));
      expect(seen, greaterThan(0));
      expect(seen, lessThan(100));
      await tester.pump(const Duration(seconds: 2));
      expect(seen, 100);

      await tester.pumpWidget(spring(20, reduced: true));
      expect(seen, 20);
    });
  });

  group('StaggerScope', () {
    testWidgets('item masuk berurutan sesuai indeks', (tester) async {
      final progress = <int, double>{};
      Widget scope({bool reduced = false}) => _host(
        StaggerScope(
          interval: const Duration(milliseconds: 100),
          itemDuration: const Duration(milliseconds: 200),
          child: Column(
            children: [
              for (var i = 0; i < 4; i++)
                StaggerBuilder(
                  index: i,
                  builder: (context, p, _) {
                    progress[i] = p;
                    return const SizedBox(height: 10);
                  },
                ),
            ],
          ),
        ),
        reduced: reduced,
      );

      await tester.pumpWidget(scope());
      await tester.pump(const Duration(milliseconds: 150));
      expect(progress[0], greaterThan(progress[1]!));
      expect(progress[1], greaterThan(0));
      expect(progress[3], 0);

      await tester.pump(const Duration(seconds: 1));
      expect(progress.values, everyElement(1.0));
    });

    testWidgets('reduced motion: semua item langsung tampil', (tester) async {
      double? first;
      await tester.pumpWidget(
        _host(
          StaggerScope(
            child: StaggerBuilder(
              index: 5,
              builder: (context, p, _) {
                first = p;
                return const SizedBox();
              },
            ),
          ),
          reduced: true,
        ),
      );
      expect(first, 1);
    });
  });

  group('AnimatedPresenceList', () {
    Widget list(List<String> ids, {bool reduced = false}) => _host(
      AnimatedPresenceList(
        children: [for (final id in ids) Text(id, key: ValueKey(id))],
      ),
      reduced: reduced,
    );

    testWidgets('item yang dihapus keluar di tempatnya, lalu dibuang', (
      tester,
    ) async {
      await tester.pumpWidget(list(['a', 'b', 'c']));
      await tester.pumpWidget(list(['a', 'c']));

      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('b'), findsOneWidget);
      final aY = tester.getTopLeft(find.text('a')).dy;
      final bY = tester.getTopLeft(find.text('b')).dy;
      final cY = tester.getTopLeft(find.text('c')).dy;
      expect(bY, greaterThan(aY));
      expect(cY, greaterThan(bY));

      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('b'), findsNothing);
    });

    testWidgets('item yang kembali sebelum selesai keluar dipulihkan', (
      tester,
    ) async {
      await tester.pumpWidget(list(['a', 'b']));
      await tester.pumpWidget(list(['a']));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(list(['a', 'b']));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('b'), findsOneWidget);
    });

    testWidgets('reduced motion: item langsung hilang', (tester) async {
      await tester.pumpWidget(list(['a', 'b'], reduced: true));
      await tester.pumpWidget(list(['a'], reduced: true));
      expect(find.text('b'), findsNothing);
    });
  });

  group('MorphButton', () {
    testWidgets('pill ber-morph menjadi lingkaran dan hanya aktif saat idle', (
      tester,
    ) async {
      var taps = 0;
      Widget button(MorphButtonStatus status) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: MorphButton(
              label: 'Tes Koneksi',
              status: status,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      Size buttonSize() => tester.getSize(
        find.descendant(
          of: find.byType(MorphButton),
          matching: find.byType(AnimatedSize),
        ),
      );

      await tester.pumpWidget(button(MorphButtonStatus.idle));
      final idleSize = buttonSize();
      expect(idleSize.width, greaterThan(idleSize.height));
      await tester.tap(find.text('Tes Koneksi'));
      expect(taps, 1);

      await tester.pumpWidget(button(MorphButtonStatus.loading));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Lebar sedang menyusut menuju lingkaran.
      expect(buttonSize().width, lessThan(idleSize.width));

      await tester.pump(const Duration(seconds: 1));
      expect(buttonSize().width, buttonSize().height);
      await tester.tap(find.byType(MorphButton), warnIfMissed: false);
      expect(taps, 1);

      await tester.pumpWidget(button(MorphButtonStatus.success));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.bySemanticsLabel('Tes Koneksi berhasil'), findsOneWidget);
    });
  });

  group('SharedElement', () {
    Widget app({required bool reduced}) {
      return MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        body: Align(
                          alignment: Alignment.bottomRight,
                          child: SharedElement(
                            tag: 'kotak',
                            child: SizedBox(
                              key: Key('tujuan'),
                              width: 200,
                              height: 200,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: const SharedElement(
                    tag: 'kotak',
                    child: SizedBox(
                      key: Key('asal'),
                      width: 50,
                      height: 50,
                      child: ColoredBox(color: Color(0xFF1C1C1E)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('elemen terbang dan berubah ukuran di antara halaman', (
      tester,
    ) async {
      await tester.pumpWidget(app(reduced: false));
      await tester.tap(find.byKey(const Key('asal')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final size = tester.getSize(find.byKey(const Key('tujuan')));
      expect(size.width, greaterThan(50));
      expect(size.width, lessThan(200));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('reduced motion: tidak ada elemen yang terbang', (
      tester,
    ) async {
      await tester.pumpWidget(app(reduced: true));
      await tester.tap(find.byKey(const Key('asal')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.getSize(find.byKey(const Key('tujuan'))).width, 200);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('Integrasi aplikasi', () {
    setUp(() async {
      await initDependencies(
        notificationService: const NoOpLocalNotificationService(),
        useRemoteApi: false,
      );
    });

    void useTallPhone(WidgetTester tester) {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    testWidgets('"Kurangi Gerakan" di Pengaturan mematikan animasi aplikasi', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        const SmartHomeApp(home: MainShell(initialIndex: 3)),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      final pageContext = tester.element(find.text('Pengaturan'));
      expect(MediaQuery.disableAnimationsOf(pageContext), isFalse);

      final toggle = find.byWidgetPredicate(
        (widget) =>
            widget is AppSwitch && widget.semanticLabel == 'Kurangi Gerakan',
      );
      await tester.ensureVisible(toggle);
      await tester.pump();
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump();

      expect(MediaQuery.disableAnimationsOf(pageContext), isTrue);
      expect(tester.widget<AppSwitch>(toggle).value, isTrue);
    });

    testWidgets('pengaturan sistem mengunci "Kurangi Gerakan" tetap aktif', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SmartHomeApp(home: MainShell(initialIndex: 3)),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final toggle = tester.widget<AppSwitch>(
        find.byWidgetPredicate(
          (widget) =>
              widget is AppSwitch && widget.semanticLabel == 'Kurangi Gerakan',
        ),
      );
      expect(toggle.value, isTrue);
      expect(toggle.onChanged, isNull);
      expect(
        find.text('Aktif mengikuti pengaturan aksesibilitas perangkat'),
        findsOneWidget,
      );
    });

    testWidgets('notifikasi yang dihapus beranimasi keluar lalu hilang', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        const SmartHomeApp(home: MainShell(initialIndex: 2)),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      const title = 'Hemat Energi 15%';
      expect(find.text(title), findsOneWidget);
      final removeButton = find.descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(StaggerItem),
        ),
        matching: find.text('Hapus'),
      );
      await tester.tap(removeButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Masih terlihat selama animasi keluar.
      expect(find.text(title), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(title), findsNothing);
    });
  });
}
