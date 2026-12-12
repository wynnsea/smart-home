import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../animation/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum LiquidGlassTone { light, dark, subtle }

/// Latar belakang ambient bergaya iPhone Liquid Glass dengan gradasi mutiara
/// dan cahaya lembut agar efek refraksi `BackdropFilter` terlihat hidup.
class LiquidGlassBackground extends StatefulWidget {
  const LiquidGlassBackground({super.key, required this.child});

  final Widget child;

  @override
  State<LiquidGlassBackground> createState() => _LiquidGlassBackgroundState();
}

class _LiquidGlassBackgroundState extends State<LiquidGlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ambientController.stop();
      _ambientController.value = 0.25;
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF3F6FB), Color(0xFFEAF0F7), Color(0xFFE5F2EE)],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _ambientController,
          builder: (context, _) {
            final t = _ambientController.value;
            return Stack(
              children: [
                Positioned(
                  top: -90 + (t * 28),
                  right: -60 - (t * 20),
                  child: _GlowOrb(
                    size: 280,
                    color: AppColors.orbSky.withValues(alpha: 0.34),
                  ),
                ),
                Positioned(
                  top: 210 - (t * 24),
                  left: -100 + (t * 22),
                  child: _GlowOrb(
                    size: 260,
                    color: AppColors.orbMint.withValues(alpha: 0.24),
                  ),
                ),
                Positioned(
                  bottom: -80 + (t * 22),
                  right: -40 + (t * 18),
                  child: _GlowOrb(
                    size: 270,
                    color: AppColors.orbLavender.withValues(alpha: 0.26),
                  ),
                ),
              ],
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}

/// Wadah kaca cair (Liquid Glass) ala iPhone dengan blur, specular border,
/// inner sheen gradient, dan bayangan halus.
class LiquidGlassContainer extends StatelessWidget {
  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.tone = LiquidGlassTone.light,
    this.borderRadius = AppTheme.cardRadius,
    this.blurSigma = 22,
    this.padding,
    this.minHeight,
    this.onTap,
    this.duration = const Duration(milliseconds: 250),
  });

  final Widget child;
  final LiquidGlassTone tone;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final double? minHeight;
  final VoidCallback? onTap;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    // Perubahan tone hanya pergantian warna, jadi tetap di-fade (singkat)
    // saat gerak dikurangi.
    final duration = Motion.fadeDuration(context, this.duration);

    final List<Color> gradientColors;
    final Color borderColor;
    final Color shadowColor;
    final Color splashColor;

    switch (tone) {
      case LiquidGlassTone.light:
        gradientColors = [
          AppColors.surface.withValues(alpha: 0.78),
          AppColors.surface.withValues(alpha: 0.48),
        ];
        borderColor = AppColors.surface.withValues(alpha: 0.9);
        shadowColor = AppColors.dark.withValues(alpha: 0.06);
        splashColor = AppColors.dark.withValues(alpha: 0.08);
      case LiquidGlassTone.dark:
        gradientColors = [
          AppColors.darkGlass.withValues(alpha: 0.88),
          AppColors.dark.withValues(alpha: 0.78),
        ];
        borderColor = AppColors.surface.withValues(alpha: 0.22);
        shadowColor = AppColors.dark.withValues(alpha: 0.16);
        splashColor = AppColors.surface.withValues(alpha: 0.12);
      case LiquidGlassTone.subtle:
        gradientColors = [
          AppColors.surface.withValues(alpha: 0.62),
          AppColors.surface.withValues(alpha: 0.34),
        ];
        borderColor = AppColors.surface.withValues(alpha: 0.75);
        shadowColor = AppColors.dark.withValues(alpha: 0.04);
        splashColor = AppColors.dark.withValues(alpha: 0.07);
    }

    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (minHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight!),
        child: content,
      );
    }

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: splashColor,
          highlightColor: splashColor.withValues(alpha: 0.05),
          child: content,
        ),
      );
    }

    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
