import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../animation/animated_presence.dart';
import '../animation/hero_tags.dart';
import '../animation/motion.dart';
import '../animation/shared_element.dart';
import '../animation/spring.dart';
import '../theme/app_colors.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadNotificationCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int unreadNotificationCount;

  static const _items = [
    (icon: Icons.home_rounded, label: 'Beranda'),
    (icon: Icons.bar_chart_rounded, label: 'Statistik'),
    (icon: Icons.notifications_none_rounded, label: 'Notifikasi'),
    (icon: Icons.tune_rounded, label: 'Pengaturan'),
  ];

  @override
  Widget build(BuildContext context) {
    // Bilah di `MainShell` dan di halaman detail berbagi tag yang sama,
    // sehingga bilah tampak diam di tempat saat halaman berganti.
    return SharedElement(
      tag: HeroTags.bottomNav,
      arc: false,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.1),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.surface.withValues(alpha: 0.82),
                        AppColors.surface.withValues(alpha: 0.56),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.surface.withValues(alpha: 0.92),
                      width: 1.3,
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final slotWidth = constraints.maxWidth / _items.length;
                      return Stack(
                        children: [
                          // Pill kaca meregang ke tab tujuan lalu menyusut,
                          // seperti tetesan cairan.
                          LiquidIndicator(
                            left: currentIndex * slotWidth + 4,
                            width: slotWidth - 8,
                            top: 2,
                            bottom: 2,
                            child: const _IndicatorPill(),
                          ),
                          Row(
                            children: [
                              for (final (index, item) in _items.indexed)
                                Expanded(
                                  child: _NavItem(
                                    icon: item.icon,
                                    label: item.label,
                                    isSelected: index == currentIndex,
                                    showBadge:
                                        index == 2 &&
                                        unreadNotificationCount > 0,
                                    onTap: () => onTap(index),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.showBadge,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final bool showBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SpringBuilder(
                      value: isSelected ? 1.15 : 1.0,
                      spring: MotionSprings.snappy,
                      builder: (context, scale, icon) =>
                          Transform.scale(scale: scale, child: icon),
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          end: isSelected
                              ? AppColors.dark
                              : AppColors.textSecondary,
                        ),
                        duration: Motion.fadeDuration(
                          context,
                          MotionDurations.short,
                        ),
                        builder: (context, color, _) =>
                            Icon(icon, size: 25, color: color),
                      ),
                    ),
                    // Badge muncul dengan pantulan dan menyusut saat semua
                    // notifikasi sudah dibaca.
                    Positioned(
                      top: -2,
                      right: -4,
                      child: AnimatedVisibility(
                        visible: showBadge,
                        child: const _Badge(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                SpringBuilder(
                  value: isSelected ? 1.0 : 0.0,
                  spring: MotionSprings.bouncy,
                  child: const _SelectedDot(),
                  builder: (context, t, dot) => Transform.scale(
                    scale: math.max(0.0, t),
                    child: Opacity(opacity: t.clamp(0.0, 1.0), child: dot),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IndicatorPill extends StatelessWidget {
  const _IndicatorPill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surface.withValues(alpha: 0.92),
            AppColors.surface.withValues(alpha: 0.55),
          ],
        ),
        border: Border.all(
          color: AppColors.surface.withValues(alpha: 0.95),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _SelectedDot extends StatelessWidget {
  const _SelectedDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: AppColors.dark,
        shape: BoxShape.circle,
      ),
    );
  }
}
