import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/motion.dart';
import '../../../../core/animation/rolling_number.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../../home/presentation/widgets/device_icon.dart';
import '../../domain/entities/ac_state.dart';

class DeviceListTile extends StatelessWidget {
  const DeviceListTile({
    super.key,
    required this.device,
    required this.onToggle,
  });

  final RelatedDevice device;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      tone: LiquidGlassTone.subtle,
      borderRadius: 22,
      blurSigma: 18,
      onTap: () => onToggle(!device.isOn),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          AnimatedContainer(
            duration: Motion.fadeDuration(context, MotionDurations.medium),
            curve: MotionCurves.enter,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: device.isOn
                  ? AppColors.dark
                  : AppColors.dark.withValues(alpha: 0.72),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              deviceTypeIcon(device.type),
              size: 20,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  device.nama,
                  style: AppTheme.cardTitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                RollingText(
                  device.statusText,
                  style: AppTheme.subtitle(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppSwitch(
            value: device.isOn,
            onChanged: onToggle,
            semanticLabel: 'Sakelar ${device.nama}',
          ),
        ],
      ),
    );
  }
}
