import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/motion.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/animation/rolling_number.dart';
import '../../../../core/animation/spring.dart';
import '../../../../core/animation/stagger.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/energy_stats.dart';
import '../bloc/statistics_bloc.dart';

/// Urutan stagger elemen halaman (indeks [StaggerItem]).
abstract final class _Slot {
  static const header = 0;
  static const period = 1;
  static const summary = 2;
  static const chart = 3;
  static const roomsTitle = 4;
  static const firstRoom = 5;
}

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      // Seluruh isi halaman masuk bertahap saat tab pertama kali dibuka.
      child: StaggerScope(
        initialDelay: const Duration(milliseconds: 40),
        interval: const Duration(milliseconds: 50),
        maxStaggeredItems: 11,
        child: BlocBuilder<StatisticsBloc, StatisticsState>(
          builder: (context, state) {
            final stats = state.stats;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                14,
                AppTheme.pagePadding,
                108,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StaggerItem(
                    index: _Slot.header,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistik Energi',
                          style: AppTheme.greeting(context)
                              .copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pantau efisiensi listrik rumah Anda',
                          style: AppTheme.subtitle(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StaggerItem(
                    index: _Slot.period,
                    child: _PeriodSegmentedGlass(
                      selected: state.period,
                      onSelected: (period) => context
                          .read<StatisticsBloc>()
                          .add(StatisticsPeriodChanged(period)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (stats == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: AppLoadingIndicator()),
                    )
                  else ...[
                    StaggerItem(
                      index: _Slot.summary,
                      child: _SummaryDarkGlassCard(stats: stats),
                    ),
                    const SizedBox(height: 16),
                    StaggerItem(
                      index: _Slot.chart,
                      child: _EnergyBarChartCard(
                        points: stats.points,
                        selectedIndex: state.selectedBarIndex,
                        onSelect: (index) => context.read<StatisticsBloc>().add(
                          StatisticsBarSelected(index),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    StaggerItem(
                      index: _Slot.roomsTitle,
                      child: Text(
                        'Pemakaian per Ruangan',
                        style: AppTheme.cardTitle(context),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(stats.roomBreakdowns.length, (index) {
                      final item = stats.roomBreakdowns[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == stats.roomBreakdowns.length - 1
                              ? 0
                              : 10,
                        ),
                        child: StaggerItem(
                          index: _Slot.firstRoom + index,
                          offset: const Offset(0, 16),
                          child: _RoomBreakdownTile(
                            item: item,
                            staggerIndex: _Slot.firstRoom + index,
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PeriodSegmentedGlass extends StatelessWidget {
  const _PeriodSegmentedGlass({
    required this.selected,
    required this.onSelected,
  });

  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onSelected;

  static const _options = [
    (period: StatsPeriod.hari, label: 'Hari Ini'),
    (period: StatsPeriod.minggu, label: 'Minggu Ini'),
    (period: StatsPeriod.bulan, label: 'Bulan Ini'),
  ];

  @override
  Widget build(BuildContext context) {
    final activeIndex = _options.indexWhere((o) => o.period == selected);

    return LiquidGlassContainer(
      tone: LiquidGlassTone.subtle,
      borderRadius: 22,
      blurSigma: 18,
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / _options.length;
          return Stack(
            children: [
              LiquidIndicator(
                left: activeIndex * itemWidth,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.dark,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              Row(
                children: _options.map((option) {
                  final isSelected = option.period == selected;
                  return Expanded(
                    child: Material(
                      type: MaterialType.transparency,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onSelected(option.period),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: Motion.fadeDuration(
                                context,
                                MotionDurations.short,
                              ),
                              style: Theme.of(context).textTheme.labelMedium!
                                  .copyWith(
                                    fontSize: 12.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.surface
                                        : AppColors.textSecondary,
                                  ),
                              child: Text(
                                option.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryDarkGlassCard extends StatelessWidget {
  const _SummaryDarkGlassCard({required this.stats});

  final EnergyStats stats;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      tone: LiquidGlassTone.dark,
      borderRadius: AppTheme.cardRadius,
      blurSigma: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pemakaian',
                      style: AppTheme.subtitle(
                        context,
                        color: AppColors.surface.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          // Ganti periode: hanya digit yang berubah yang
                          // bergulung, angka baru masuk/keluar dengan melebar.
                          RollingNumber(
                            value: stats.totalKwh,
                            fractionDigits: 1,
                            style: AppTheme.energyValue(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'kWh',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.surface,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_down_rounded,
                      size: 16,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 4),
                    RollingNumber(
                      value: stats.savingPercent,
                      prefix: 'Hemat ',
                      suffix: '%',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.surface.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: AppColors.surface,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Estimasi Biaya',
                    style: AppTheme.subtitle(
                      context,
                      color: AppColors.surface.withValues(alpha: 0.78),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                RollingNumber(
                  value: stats.estimatedCostRp,
                  prefix: 'Rp',
                  groupSeparator: '.',
                  style: AppTheme.cardTitle(context, color: AppColors.surface),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EnergyBarChartCard extends StatelessWidget {
  const _EnergyBarChartCard({
    required this.points,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<EnergyBarPoint> points;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final safeIndex = selectedIndex.clamp(0, points.length - 1);
    final selectedPoint = points[safeIndex];
    final maxKwh = points
        .map((p) => p.kwh)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1.0, double.infinity);
    final colorDuration = Motion.fadeDuration(context, MotionDurations.medium);

    return LiquidGlassContainer(
      tone: LiquidGlassTone.light,
      borderRadius: AppTheme.cardRadius,
      blurSigma: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Grafik Konsumsi', style: AppTheme.cardTitle(context)),
                    const SizedBox(height: 2),
                    Text(
                      'Ketuk batang untuk melihat rincian',
                      style: AppTheme.subtitle(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dark,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: RollingNumber(
                  value: selectedPoint.kwh,
                  fractionDigits: 1,
                  suffix: ' kWh',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _SelectedPointCaption(point: selectedPoint),
          const SizedBox(height: 18),
          // Batang tumbuh bertahap dari kiri saat grafik pertama tampil.
          StaggerScope(
            initialDelay: const Duration(milliseconds: 220),
            interval: const Duration(milliseconds: 45),
            itemDuration: const Duration(milliseconds: 520),
            child: SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(points.length, (index) {
                  final point = points[index];
                  final isSelected = index == safeIndex;
                  final barHeight = ((point.kwh / maxKwh) * 104).clamp(
                    18.0,
                    104.0,
                  );

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: PressableScale(
                        child: Material(
                          type: MaterialType.transparency,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => onSelect(index),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _SpringBar(
                                  height: barHeight,
                                  staggerIndex: index,
                                  child: AnimatedContainer(
                                    duration: colorDuration,
                                    curve: MotionCurves.enter,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: isSelected
                                          ? const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                AppColors.accent,
                                                AppColors.dark,
                                              ],
                                            )
                                          : LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                AppColors.dark.withValues(
                                                  alpha: 0.22,
                                                ),
                                                AppColors.dark.withValues(
                                                  alpha: 0.1,
                                                ),
                                              ],
                                            ),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.dark.withValues(
                                                alpha: 0.2,
                                              )
                                            : AppColors.surface.withValues(
                                                alpha: 0.85,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  point.label,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontSize: 11,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? AppColors.textPrimary
                                            : AppColors.textSecondary,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keterangan batang terpilih: label hari/jam bergulung, biaya bergulung
/// per digit.
class _SelectedPointCaption extends StatelessWidget {
  const _SelectedPointCaption({required this.point});

  final EnergyBarPoint point;

  @override
  Widget build(BuildContext context) {
    final style = AppTheme.subtitle(context, color: AppColors.textPrimary);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(child: RollingText(point.label, style: style)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text('•', style: style),
        ),
        RollingNumber(
          value: point.costRp,
          prefix: 'Rp',
          groupSeparator: '.',
          style: style,
        ),
      ],
    );
  }
}

/// Tinggi batang grafik: tumbuh dari 0 sesuai urutan stagger, lalu bergerak
/// dengan pegas (sedikit memantul) setiap kali nilainya berubah.
class _SpringBar extends StatelessWidget {
  const _SpringBar({
    required this.height,
    required this.staggerIndex,
    required this.child,
  });

  final double height;
  final int staggerIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SpringBuilder(
      value: height,
      from: 0,
      spring: MotionSprings.bouncy,
      child: child,
      builder: (context, springHeight, bar) => StaggerBuilder(
        index: staggerIndex,
        child: bar,
        builder: (context, progress, bar) => SizedBox(
          height: math.max(0.0, springHeight) * progress,
          child: bar,
        ),
      ),
    );
  }
}

class _RoomBreakdownTile extends StatelessWidget {
  const _RoomBreakdownTile({required this.item, required this.staggerIndex});

  final RoomEnergyBreakdown item;
  final int staggerIndex;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      tone: LiquidGlassTone.light,
      borderRadius: 22,
      blurSigma: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.roomName,
                      style: AppTheme.cardTitle(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    RollingNumber(
                      value: item.activeDevices,
                      suffix: ' perangkat aktif',
                      style: AppTheme.subtitle(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RollingNumber(
                value: item.kwh,
                fractionDigits: 1,
                suffix: ' kWh',
                style: AppTheme.cardTitle(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: 7,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.dark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                // Bar terisi seiring kartu masuk, lalu memanjang/memendek
                // dengan pegas saat periode berganti.
                child: SpringBuilder(
                  value: item.percentage.clamp(0.0, 1.0),
                  spring: MotionSprings.smooth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.dark, AppColors.accentDeep],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  builder: (context, fraction, bar) => StaggerBuilder(
                    index: staggerIndex,
                    child: bar,
                    builder: (context, progress, bar) => SizedBox(
                      width:
                          constraints.maxWidth *
                          (fraction * progress).clamp(0.0, 1.0),
                      height: 7,
                      child: bar,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
