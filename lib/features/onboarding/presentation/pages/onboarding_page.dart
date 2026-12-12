import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/fade_slide_in.dart';
import '../../../../core/animation/motion.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_logo_bubble.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../../../core/widgets/main_shell.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  late final AnimationController _heroController;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  bool _isAuthenticating = false;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    final heroCurve = CurvedAnimation(
      parent: _heroController,
      curve: Curves.easeOutCubic,
    );
    _heroFade = Tween<double>(begin: 0, end: 1).animate(heroCurve);
    _heroScale = Tween<double>(begin: 1.08, end: 1.0).animate(heroCurve);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    final pulseCurve = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeOut,
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.16).animate(pulseCurve);
    _pulseOpacity = Tween<double>(begin: 0.65, end: 0.0).animate(pulseCurve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _heroController.value = 1.0;
      _pulseController.stop();
      _pulseController.value = 0.0;
    } else {
      if (_heroController.status == AnimationStatus.dismissed) {
        _heroController.forward();
      }
      if (!_pulseController.isAnimating) {
        _pulseController.repeat();
      }
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _heroController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onFingerprintTap() {
    if (_isAuthenticating) return;
    setState(() => _isAuthenticating = true);

    _navTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      // Logo "terbang" ke header beranda (shared element) selama transisi
      // ini. Saat gerak dikurangi: tanpa logo terbang dan hanya fade singkat.
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: Motion.fadeDuration(
            context,
            const Duration(milliseconds: 500),
          ),
          reverseTransitionDuration: Motion.fadeDuration(
            context,
            const Duration(milliseconds: 350),
          ),
          pageBuilder: (_, _, _) => const MainShell(),
          transitionsBuilder: (context, animation, _, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: MotionCurves.enter,
            );
            if (Motion.isReduced(context)) {
              return FadeTransition(opacity: curved, child: child);
            }
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LiquidGlassBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final heroHeight = (constraints.maxHeight * 0.52).clamp(
                220.0,
                460.0,
              );

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                        child: FadeTransition(
                          opacity: _heroFade,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                              bottom: Radius.circular(30),
                            ),
                            child: ScaleTransition(
                              scale: _heroScale,
                              child: OnboardingLogoShowcase(height: heroHeight),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 22, 28, 26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 150),
                              child: Text(
                                'Kendalikan Rumah\nDengan Mudah',
                                textAlign: TextAlign.center,
                                style: AppTheme.onboardingTitle(context),
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 250),
                              child: Text(
                                'Atur perangkat rumah Anda kapan saja, di mana saja.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                      height: 1.45,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 350),
                              child: Text(
                                'Tempelkan jari untuk membuka',
                                textAlign: TextAlign.center,
                                style: AppTheme.subtitle(context),
                              ),
                            ),
                            const SizedBox(height: 14),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 450),
                              child: _FingerprintButton(
                                isAuthenticating: _isAuthenticating,
                                pulseScale: _pulseScale,
                                pulseOpacity: _pulseOpacity,
                                onTap: _onFingerprintTap,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Showcase hero Liquid Glass yang menampilkan logo rumah pintar wynnsea.
class OnboardingLogoShowcase extends StatelessWidget {
  const OnboardingLogoShowcase({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final logoSize = (height * 0.44).clamp(92.0, 164.0);

    return LiquidGlassContainer(
      tone: LiquidGlassTone.light,
      borderRadius: 30,
      blurSigma: 26,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -36,
              right: -24,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.orbSky.withValues(alpha: 0.36),
                      AppColors.orbSky.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -44,
              left: -26,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.orbMint.withValues(alpha: 0.32),
                      AppColors.orbMint.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Shared element: gelembung ini menyusut ke header beranda.
                AppLogoBubble(
                  size: logoSize + 48,
                  logoSize: logoSize,
                  borderRadius: 40,
                ),
                const SizedBox(height: 16),
                LiquidGlassContainer(
                  tone: LiquidGlassTone.subtle,
                  borderRadius: 30,
                  blurSigma: 14,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Text(
                    'Smart Home',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FingerprintButton extends StatelessWidget {
  const _FingerprintButton({
    required this.isAuthenticating,
    required this.pulseScale,
    required this.pulseOpacity,
    required this.onTap,
  });

  final bool isAuthenticating;
  final Animation<double> pulseScale;
  final Animation<double> pulseOpacity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!disableAnimations)
            AnimatedBuilder(
              animation: pulseScale,
              builder: (context, _) {
                return Transform.scale(
                  scale: pulseScale.value,
                  child: Opacity(
                    opacity: pulseOpacity.value,
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.dark.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface.withValues(alpha: 0.55),
              border: Border.all(
                color: AppColors.surface.withValues(alpha: 0.92),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),
          PressableScale(
            pressedScale: 0.92,
            enabled: !isAuthenticating,
            child: Semantics(
              label: 'Buka dengan sidik jari',
              button: true,
              child: Material(
                color: AppColors.dark,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                elevation: 4,
                shadowColor: AppColors.dark.withValues(alpha: 0.28),
                child: InkWell(
                  onTap: isAuthenticating ? null : onTap,
                  customBorder: const CircleBorder(),
                  splashColor: AppColors.surface.withValues(alpha: 0.2),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: Motion.fadeDuration(
                          context,
                          const Duration(milliseconds: 220),
                        ),
                        transitionBuilder: (child, animation) =>
                            disableAnimations
                            ? FadeTransition(opacity: animation, child: child)
                            : FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.6,
                                    end: 1,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                        child: isAuthenticating
                            ? const SizedBox(
                                key: ValueKey('loading'),
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: AppColors.surface,
                                ),
                              )
                            : const Icon(
                                Icons.fingerprint_rounded,
                                key: ValueKey('fingerprint'),
                                color: AppColors.surface,
                                size: 34,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
