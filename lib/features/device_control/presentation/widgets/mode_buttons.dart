import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/ac_state.dart';

class ModeButtons extends StatelessWidget {
  const ModeButtons({
    super.key,
    required this.selectedMode,
    required this.onSelected,
    this.enabled = true,
  });

  final AcMode selectedMode;
  final ValueChanged<AcMode> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModePillButton(
            label: 'Otomatis',
            isSelected: selectedMode == AcMode.otomatis,
            enabled: enabled,
            onTap: () => onSelected(AcMode.otomatis),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ModePillButton(
            label: 'Ayun',
            isSelected: selectedMode == AcMode.ayun,
            enabled: enabled,
            onTap: () => onSelected(AcMode.ayun),
          ),
        ),
      ],
    );
  }
}

class _ModePillButton extends StatelessWidget {
  const _ModePillButton({
    required this.label,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 220);

    return PressableScale(
      enabled: enabled,
      child: LiquidGlassContainer(
        tone: isSelected ? LiquidGlassTone.dark : LiquidGlassTone.light,
        borderRadius: AppTheme.pillRadius,
        blurSigma: 18,
        onTap: enabled ? onTap : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: duration,
            curve: Curves.easeOutCubic,
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.surface : AppColors.dark,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
