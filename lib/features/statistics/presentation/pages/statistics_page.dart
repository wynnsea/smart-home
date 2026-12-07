import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/fade_slide_in.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/energy_stats.dart';
import '../bloc/statistics_bloc.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  static String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer('Rp');
    for (var i = 0; i < digits.length; i++) {
      final fromRight = digits.length - i;
      buffer.write(digits[i]);
      if (fromRight > 1 && fromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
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
                FadeSlideIn(
                  delay: const Duration(milliseconds: 40),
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
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  child: _PeriodSegmentedGlass(
                    selected: state.period,
                    onSelected: (period) => context.read<StatisticsBloc>().add(
                      StatisticsPeriodChanged(period),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (stats == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 64),
                    child: Center(child: AppLoadingIndicator()),
                  )
                else ...[
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 140),
                    child: _SummaryDarkGlassCard(
                      stats: stats,
                      formatRupiah: _formatRupiah,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 190),
                    child: _EnergyBarChartCard(
                      points: stats.points,
                      selectedIndex: state.selectedBarIndex,
                      formatRupiah: _formatRupiah,
                      onSelect: (index) => context.read<StatisticsBloc>().add(
                        StatisticsBarSelected(index),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 240),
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
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 260 + index * 50),
                        offsetY: 16,
                        child: _RoomBreakdownTile(item: item),
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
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
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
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
                              duration: const Duration(milliseconds: 200),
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
  const _SummaryDarkGlassCard({
    required this.stats,
    required this.formatRupiah,
  });

  final EnergyStats stats;
  final String Function(int) formatRupiah;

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
                          Text(
                            stats.totalKwh.toStringAsFixed(1),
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
                    Text(
                      'Hemat ${stats.savingPercent}%',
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
                Text(
                  formatRupiah(stats.estimatedCostRp),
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
    required this.formatRupiah,
    required this.onSelect,
  });

  final List<EnergyBarPoint> points;
  final int selectedIndex;
  final String Function(int) formatRupiah;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final safeIndex = selectedIndex.clamp(0, points.length - 1);
    final selectedPoint = points[safeIndex];
    final maxKwh = points
        .map((p) => p.kwh)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1.0, double.infinity);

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
                child: Text(
                  '${selectedPoint.kwh.toStringAsFixed(1)} kWh',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${selectedPoint.label} • ${formatRupiah(selectedPoint.costRp)}',
            style: AppTheme.subtitle(context, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 18),
          SizedBox(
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
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                                height: barHeight,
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
                                        ? AppColors.dark.withValues(alpha: 0.2)
                                        : AppColors.surface.withValues(
                                            alpha: 0.85,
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
        ],
      ),
    );
  }
}

class _RoomBreakdownTile extends StatelessWidget {
  const _RoomBreakdownTile({required this.item});

  final RoomEnergyBreakdown item;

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
                    Text(
                      '${item.activeDevices} perangkat aktif',
                      style: AppTheme.subtitle(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${item.kwh.toStringAsFixed(1)} kWh',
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
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  width: constraints.maxWidth * item.percentage.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.dark, AppColors.accentDeep],
                    ),
                    borderRadius: BorderRadius.circular(4),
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
