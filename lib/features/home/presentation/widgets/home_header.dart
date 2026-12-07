import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/user_profile.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userProfile,
    required this.date,
    required this.onSettingsTap,
  });

  final UserProfile userProfile;
  final DateTime date;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LiquidGlassContainer(
          tone: LiquidGlassTone.light,
          borderRadius: 24,
          blurSigma: 18,
          child: const SizedBox(
            width: 46,
            height: 46,
            child: Center(child: AppLogo(size: 28, color: AppColors.dark)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Halo ${userProfile.name}',
                style: AppTheme.greeting(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                IndonesianDateFormat.full(date),
                style: AppTheme.subtitle(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PressableScale(
          child: LiquidGlassContainer(
            tone: LiquidGlassTone.light,
            borderRadius: 22,
            blurSigma: 18,
            onTap: onSettingsTap,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Icon(
                  Icons.settings_rounded,
                  size: 22,
                  color: AppColors.dark,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
