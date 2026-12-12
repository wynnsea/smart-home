import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'animated_presence.dart';
import 'motion.dart';
import 'spring.dart';

enum MorphButtonStatus { idle, loading, success, failure }

/// Tombol yang ber-*morph*: pill berlabel ⇄ lingkaran berisi indikator
/// status (loading, sukses, gagal).
///
/// Lebar dianimasikan dengan kurva pegas (sedikit "squash" saat menjadi
/// lingkaran), warna di-lerp, dan isi berganti dengan fade + skala. Saat
/// gagal tombol bergetar singkat. Hanya bisa diketuk saat [status] idle.
class MorphButton extends StatelessWidget {
  const MorphButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.status = MorphButtonStatus.idle,
    this.expand = false,
    this.height = 46,
    this.background = AppColors.dark,
    this.foreground = AppColors.surface,
    this.borderColor,
    this.textStyle,
    this.horizontalPadding = 18,
  });

  final String label;
  final VoidCallback? onPressed;
  final MorphButtonStatus status;

  /// Saat idle, isi seluruh lebar yang tersedia (mis. di dalam [Expanded]).
  final bool expand;
  final double height;

  /// Warna saat idle. Status lain memakai warna semantik aplikasi.
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final TextStyle? textStyle;

  /// Jarak kiri-kanan label saat idle.
  final double horizontalPadding;

  static final SpringCurve _morphCurve = SpringCurve(MotionSprings.bouncy);
  static final AnimatedSwitcherLayoutBuilder _layout =
      SwitcherLayouts.sizeToCurrent();

  @override
  Widget build(BuildContext context) {
    final isIdle = status == MorphButtonStatus.idle;
    final reduced = Motion.isReduced(context);
    final (Color fill, Color ink, Color? border) = switch (status) {
      MorphButtonStatus.idle => (background, foreground, borderColor),
      MorphButtonStatus.loading => (AppColors.dark, AppColors.surface, null),
      MorphButtonStatus.success => (
        AppColors.accentDeep,
        AppColors.surface,
        null,
      ),
      MorphButtonStatus.failure => (AppColors.danger, AppColors.surface, null),
    };
    final semanticLabel = switch (status) {
      MorphButtonStatus.idle => label,
      MorphButtonStatus.loading => '$label, sedang diproses',
      MorphButtonStatus.success => '$label berhasil',
      MorphButtonStatus.failure => '$label gagal',
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final idleWidth = expand && constraints.hasBoundedWidth
            ? constraints.maxWidth
            : null;

        final Widget content = isIdle
            ? SizedBox(
                key: const ValueKey('idle'),
                width: idleWidth,
                height: height,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (textStyle ??
                                  Theme.of(context).textTheme.labelLarge ??
                                  const TextStyle())
                              .copyWith(
                                color: ink,
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                  ),
                ),
              )
            : SizedBox.square(
                key: ValueKey(status),
                dimension: height,
                child: Center(child: _statusIcon(ink)),
              );

        return Align(
          heightFactor: 1,
          child: _FailureShake(
            active: status == MorphButtonStatus.failure,
            child: Semantics(
              button: true,
              enabled: isIdle && onPressed != null,
              liveRegion: !isIdle,
              label: semanticLabel,
              excludeSemantics: true,
              child: AnimatedContainer(
                duration: Motion.fadeDuration(context, MotionDurations.medium),
                curve: MotionCurves.inOut,
                height: height,
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                  color: fill,
                  shape: StadiumBorder(
                    side: border == null
                        ? BorderSide.none
                        : BorderSide(color: border, width: 1.2),
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: isIdle ? onPressed : null,
                    child: AnimatedSize(
                      duration: Motion.sizeDuration(
                        context,
                        _morphCurve.settleDuration,
                      ),
                      curve: _morphCurve,
                      child: AnimatedSwitcher(
                        duration: Motion.fadeDuration(
                          context,
                          MotionDurations.short,
                        ),
                        switchInCurve: MotionCurves.enter,
                        switchOutCurve: MotionCurves.exitReversed,
                        // Ukuran mengikuti isi terbaru sehingga morph lebar
                        // dimulai seketika; isi lama memudar di tempat.
                        layoutBuilder: _layout,
                        transitionBuilder: (child, animation) {
                          if (reduced) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          }
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.6,
                                end: 1,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: content,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statusIcon(Color color) {
    return switch (status) {
      MorphButtonStatus.loading => SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2.2, color: color),
      ),
      MorphButtonStatus.success => Icon(
        Icons.check_rounded,
        size: 22,
        color: color,
      ),
      MorphButtonStatus.failure => Icon(
        Icons.close_rounded,
        size: 22,
        color: color,
      ),
      MorphButtonStatus.idle => const SizedBox.shrink(),
    };
  }
}

/// Getaran horizontal singkat yang meredam, diputar sekali saat [active]
/// berubah menjadi `true`.
class _FailureShake extends StatefulWidget {
  const _FailureShake({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_FailureShake> createState() => _FailureShakeState();
}

class _FailureShakeState extends State<_FailureShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: MotionDurations.long,
  );

  @override
  void didUpdateWidget(covariant _FailureShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !Motion.isReduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 6) * 6 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
