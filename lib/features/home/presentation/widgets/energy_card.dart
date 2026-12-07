import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/energy_usage.dart';

class EnergyCard extends StatefulWidget {
  const EnergyCard({
    super.key,
    required this.energyUsage,
    required this.onDetailTap,
  });

  final EnergyUsage energyUsage;
  final VoidCallback onDetailTap;

  @override
  State<EnergyCard> createState() => _EnergyCardState();
}

class _EnergyCardState extends State<EnergyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boltController;
  late final Animation<double> _boltOpacity;

  @override
  void initState() {
    super.initState();
    _boltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _boltOpacity = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _boltController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _boltController.stop();
      _boltController.value = 1.0;
    } else if (!_boltController.isAnimating) {
      _boltController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _boltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final energy = widget.energyUsage;

    return LiquidGlassContainer(
      tone: LiquidGlassTone.dark,
      borderRadius: AppTheme.cardRadius,
      blurSigma: 26,
      child: Stack(
        children: [
          Positioned(
            bottom: -45,
            left: -25,
            child: IgnorePointer(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: 0.22),
                      AppColors.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            IndonesianDateFormat.short(energy.date),
                            style: AppTheme.subtitle(
                              context,
                              color: AppColors.surface.withValues(alpha: 0.72),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Pemakaian Energi',
                            style: AppTheme.cardTitle(
                              context,
                              color: AppColors.surface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FadeTransition(
                      opacity: _boltOpacity,
                      child: const _SpeedBoltIllustration(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: energy.kwh),
                              duration: disableAnimations
                                  ? Duration.zero
                                  : const Duration(seconds: 1),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) {
                                return Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      value.toStringAsFixed(1),
                                      style: AppTheme.energyValue(context),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'kWh',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.surface,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            energy.comparisonText,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.surface.withValues(
                                    alpha: 0.65,
                                  ),
                                  fontSize: 11,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    PressableScale(
                      child: Material(
                        color: AppColors.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(
                          AppTheme.pillRadius,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: widget.onDetailTap,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Text(
                              'Lihat Detail',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: AppColors.dark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedBoltIllustration extends StatelessWidget {
  const _SpeedBoltIllustration();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(14),
            const SizedBox(height: 6),
            _line(20),
            const SizedBox(height: 6),
            _line(12),
          ],
        ),
        const SizedBox(width: 2),
        const Icon(Icons.bolt_rounded, size: 54, color: AppColors.surface),
      ],
    );
  }

  Widget _line(double width) {
    return Container(
      width: width,
      height: 2.5,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
