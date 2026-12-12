import 'package:material_ui/material_ui.dart';

import '../animation/motion.dart';
import '../animation/spring.dart';
import '../theme/app_colors.dart';

class AppSwitch extends StatefulWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.inverted = false,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool inverted;
  final String? semanticLabel;

  @override
  State<AppSwitch> createState() => _AppSwitchState();
}

class _AppSwitchState extends State<AppSwitch> {
  bool _isPressed = false;

  void _handleTap() {
    final callback = widget.onChanged;
    if (callback != null) {
      callback(!widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final Color trackColor;
    final Color knobColor;
    final Color borderColor;

    if (widget.inverted) {
      trackColor = widget.value
          ? AppColors.surface.withValues(alpha: 0.94)
          : AppColors.surface.withValues(alpha: 0.22);
      knobColor = widget.value ? AppColors.dark : AppColors.surface;
      borderColor = AppColors.surface.withValues(alpha: 0.35);
    } else {
      trackColor = widget.value
          ? AppColors.dark.withValues(alpha: 0.92)
          : AppColors.switchOff.withValues(alpha: 0.65);
      knobColor = AppColors.surface;
      borderColor = widget.value
          ? AppColors.dark.withValues(alpha: 0.12)
          : AppColors.surface.withValues(alpha: 0.85);
    }

    final colorDuration = Motion.fadeDuration(context, MotionDurations.short);

    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? _handleTap : null,
        onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _isPressed = false) : null,
        child: AnimatedContainer(
          duration: colorDuration,
          curve: MotionCurves.enter,
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1),
          ),
          // Knob berpindah dengan pegas: cepat, lalu sedikit memantul di
          // ujung lintasan. Ketukan beruntun melanjutkan kecepatannya.
          child: SpringBuilder(
            value: widget.value ? 1 : 0,
            spring: MotionSprings.snappy,
            builder: (context, position, knob) => Align(
              alignment: Alignment.lerp(
                Alignment.centerLeft,
                Alignment.centerRight,
                position,
              )!,
              child: knob,
            ),
            child: AnimatedContainer(
              duration: Motion.duration(
                context,
                const Duration(milliseconds: 140),
              ),
              curve: MotionCurves.enter,
              width: _isPressed ? 26 : 22,
              height: 22,
              decoration: BoxDecoration(
                color: knobColor,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.dark.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
