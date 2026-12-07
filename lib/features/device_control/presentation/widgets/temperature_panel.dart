import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/ac_state.dart';
import 'mode_buttons.dart';
import 'temperature_slider.dart';

class TemperaturePanel extends StatefulWidget {
  const TemperaturePanel({
    super.key,
    required this.deviceId,
    required this.title,
    required this.isOn,
    required this.suhu,
    required this.previousSuhu,
    required this.mode,
    required this.onPowerChanged,
    required this.onTemperatureChanged,
    required this.onModeSelected,
  });

  final String deviceId;
  final String title;
  final bool isOn;
  final int suhu;
  final int previousSuhu;
  final AcMode mode;
  final ValueChanged<bool> onPowerChanged;
  final ValueChanged<int> onTemperatureChanged;
  final ValueChanged<AcMode> onModeSelected;

  @override
  State<TemperaturePanel> createState() => _TemperaturePanelState();
}

class _TemperaturePanelState extends State<TemperaturePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpinning();
  }

  @override
  void didUpdateWidget(covariant TemperaturePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOn != widget.isOn) {
      _syncSpinning();
    }
  }

  void _syncSpinning() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (widget.isOn && !disableAnimations) {
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
    } else {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIncreasing = widget.suhu >= widget.previousSuhu;

    return LiquidGlassContainer(
      tone: LiquidGlassTone.light,
      borderRadius: AppTheme.cardRadius,
      blurSigma: 26,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Hero(
                tag: 'device-icon-${widget.deviceId}',
                child: Material(
                  type: MaterialType.transparency,
                  child: Container(
                    width: AppTheme.iconCircleSize,
                    height: AppTheme.iconCircleSize,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.78),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.surface.withValues(alpha: 0.95),
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: RotationTransition(
                      turns: _spinController,
                      child: const Icon(
                        Icons.air_rounded,
                        size: 20,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.title,
                  style: AppTheme.cardTitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              AppSwitch(
                value: widget.isOn,
                onChanged: widget.onPowerChanged,
                semanticLabel: 'Sakelar ${widget.title}',
              ),
            ],
          ),
          const SizedBox(height: 22),
          AnimatedOpacity(
            opacity: widget.isOn ? 1.0 : 0.45,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: IgnorePointer(
              ignoring: !widget.isOn,
              child: Column(
                children: [
                  ClipRect(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) {
                        final isIncoming =
                            child.key == ValueKey<int>(widget.suhu);
                        final direction = isIncreasing ? 1.0 : -1.0;
                        final begin = isIncoming
                            ? Offset(0, 0.35 * direction)
                            : Offset(0, -0.35 * direction);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: begin,
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        'Level ${widget.suhu}',
                        key: ValueKey<int>(widget.suhu),
                        style: AppTheme.temperatureValue(context)
                            .copyWith(fontSize: 44),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Kecepatan Kipas', style: AppTheme.subtitle(context)),
                  const SizedBox(height: 16),
                  TemperatureSlider(
                    value: widget.suhu,
                    enabled: widget.isOn,
                    onChanged: widget.onTemperatureChanged,
                  ),
                  const SizedBox(height: 18),
                  ModeButtons(
                    selectedMode: widget.mode,
                    enabled: widget.isOn,
                    onSelected: widget.onModeSelected,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
