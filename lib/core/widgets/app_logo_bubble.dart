import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../animation/hero_tags.dart';
import '../animation/shared_element.dart';
import '../theme/app_colors.dart';
import 'app_logo.dart';
import 'liquid_glass.dart';

/// Gelembung kaca berisi logo aplikasi.
///
/// Tampil besar di layar sambutan dan kecil di header beranda dengan tag
/// shared element yang sama. Saat pengguna masuk, gelembung "terbang" dari
/// tengah layar ke header sambil menyusut: ukuran, radius sudut, blur, dan
/// proporsi logonya ikut ber-morph.
class AppLogoBubble extends StatelessWidget {
  const AppLogoBubble({
    super.key,
    required this.size,
    required this.logoSize,
    required this.borderRadius,
    this.blurSigma = 18,
  });

  /// Sisi kotak isi gelembung (tanpa garis tepi kaca).
  final double size;
  final double logoSize;
  final double borderRadius;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return SharedElement(
      tag: HeroTags.appLogo,
      flightShuttleBuilder: _flightShuttle,
      child: _LogoBubbleBody(
        size: size,
        logoSize: logoSize,
        borderRadius: borderRadius,
        blurSigma: blurSigma,
      ),
    );
  }

  static Widget _flightShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final fromBody = (fromHeroContext.widget as Hero).child;
    final toBody = (toHeroContext.widget as Hero).child;
    if (fromBody is! _LogoBubbleBody || toBody is! _LogoBubbleBody) {
      return toBody;
    }

    // Nilai 0 = tampilan halaman bawah, 1 = tampilan halaman yang di-push.
    final pushed = flightDirection == HeroFlightDirection.push;
    final lower = pushed ? fromBody : toBody;
    final upper = pushed ? toBody : fromBody;
    final lowerRatio =
        lower.logoSize /
        _outerSide(pushed ? fromHeroContext : toHeroContext, lower);
    final upperRatio =
        upper.logoSize /
        _outerSide(pushed ? toHeroContext : fromHeroContext, upper);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;
            return _LogoBubbleBody(
              size: side,
              logoSize: side * lerpDouble(lowerRatio, upperRatio, t)!,
              borderRadius: lerpDouble(
                lower.borderRadius,
                upper.borderRadius,
                t,
              )!,
              blurSigma: lerpDouble(lower.blurSigma, upper.blurSigma, t)!,
              inFlight: true,
            );
          },
        );
      },
    );
  }

  /// Sisi luar gelembung (termasuk garis tepi), dibaca dari hasil layout.
  static double _outerSide(BuildContext heroContext, _LogoBubbleBody body) {
    final box = heroContext.findRenderObject();
    if (box is RenderBox && box.hasSize && box.size.shortestSide > 0) {
      return box.size.shortestSide;
    }
    return body.size;
  }
}

class _LogoBubbleBody extends StatelessWidget {
  const _LogoBubbleBody({
    required this.size,
    required this.logoSize,
    required this.borderRadius,
    required this.blurSigma,
    this.inFlight = false,
  });

  final double size;
  final double logoSize;
  final double borderRadius;
  final double blurSigma;

  /// Saat terbang nilainya sudah diinterpolasi per frame, jadi animasi
  /// implisit wadah kaca dimatikan agar tidak tertinggal.
  final bool inFlight;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      tone: LiquidGlassTone.light,
      borderRadius: borderRadius,
      blurSigma: blurSigma,
      duration: inFlight ? Duration.zero : const Duration(milliseconds: 250),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: AppLogo(size: logoSize, color: AppColors.dark),
        ),
      ),
    );
  }
}
