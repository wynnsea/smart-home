import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class TemperatureSlider extends StatelessWidget {
  const TemperatureSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('1', style: AppTheme.subtitle(context)),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.dark,
              inactiveTrackColor: const Color(0xFFD5D5D9),
              disabledActiveTrackColor: AppColors.dark.withValues(alpha: 0.4),
              disabledInactiveTrackColor: const Color(0xFFD5D5D9),
              thumbShape: const _BorderedThumbShape(thumbRadius: 11),
              overlayColor: AppColors.dark.withValues(alpha: 0.08),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              tickMarkShape: SliderTickMarkShape.noTickMark,
            ),
            child: Slider(
              min: 1,
              max: 5,
              divisions: 4,
              value: value.clamp(1, 5).toDouble(),
              label: 'Level $value',
              onChanged: enabled
                  ? (newValue) => onChanged(newValue.round())
                  : null,
            ),
          ),
        ),
        Text('5', style: AppTheme.subtitle(context)),
      ],
    );
  }
}

class _BorderedThumbShape extends SliderComponentShape {
  const _BorderedThumbShape({required this.thumbRadius});

  final double thumbRadius;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(thumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    final shadowPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: thumbRadius));
    canvas.drawShadow(
      shadowPath,
      AppColors.dark.withValues(alpha: 0.22),
      3,
      true,
    );

    final fillPaint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, thumbRadius, fillPaint);

    final borderPaint = Paint()
      ..color = AppColors.dark.withValues(alpha: 0.18)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, thumbRadius - 0.75, borderPaint);
  }
}
