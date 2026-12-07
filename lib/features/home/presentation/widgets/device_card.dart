import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/device.dart';
import 'device_icon.dart';

class DeviceCard extends StatelessWidget {
  const DeviceCard({
    super.key,
    required this.device,
    required this.onTap,
    required this.onToggle,
    this.minHeight = 166,
  });

  final Device device;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final isOn = device.isOn;
    final titleColor = isOn ? AppColors.surface : AppColors.textPrimary;
    final subtitleColor = isOn
        ? AppColors.surface.withValues(alpha: 0.65)
        : AppColors.textSecondary;
    final iconBgColor = isOn
        ? AppColors.surface.withValues(alpha: 0.16)
        : AppColors.surface.withValues(alpha: 0.72);
    final iconBorderColor = isOn
        ? AppColors.surface.withValues(alpha: 0.24)
        : AppColors.surface.withValues(alpha: 0.95);
    final iconColor = isOn ? AppColors.surface : AppColors.dark;
    const animDuration = Duration(milliseconds: 250);

    Widget iconCircle = AnimatedContainer(
      duration: animDuration,
      curve: Curves.easeOutCubic,
      width: AppTheme.iconCircleSize,
      height: AppTheme.iconCircleSize,
      decoration: BoxDecoration(
        color: iconBgColor,
        shape: BoxShape.circle,
        border: Border.all(color: iconBorderColor, width: 1),
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          deviceTypeIcon(device.type),
          key: ValueKey('${device.id}-$isOn'),
          size: 20,
          color: iconColor,
        ),
      ),
    );

    if (device.type == DeviceType.kipas || device.type == DeviceType.ac) {
      iconCircle = Hero(tag: 'device-icon-${device.id}', child: iconCircle);
    }

    return PressableScale(
      child: LiquidGlassContainer(
        tone: isOn ? LiquidGlassTone.dark : LiquidGlassTone.light,
        borderRadius: AppTheme.cardRadius,
        blurSigma: 22,
        minHeight: minHeight,
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    iconCircle,
                    if (device.favorit)
                      Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: isOn ? AppColors.accent : AppColors.textPrimary,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                AnimatedDefaultTextStyle(
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  style: AppTheme.cardTitle(context, color: titleColor),
                  child: Text(
                    device.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  style: AppTheme.subtitle(context, color: subtitleColor),
                  child: Text(
                    device.jumlah,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                    child: Text(
                      isOn ? 'Nyala' : 'Mati',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AppSwitch(
                  value: isOn,
                  inverted: isOn,
                  onChanged: onToggle,
                  semanticLabel: 'Sakelar ${device.nama}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
