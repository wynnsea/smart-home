import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'spring.dart';

/// Mengecilkan [child] sedikit saat ditekan lalu memantul kembali saat
/// dilepas, dengan pegas sehingga ketukan cepat berulang tetap mulus.
/// Saat gerak dikurangi, skala tidak berubah.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled && value) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _isPressed && !Motion.isReduced(context);

    Widget content = SpringBuilder(
      value: pressed ? widget.pressedScale : 1.0,
      // Turun cepat tanpa pantulan, naik kembali dengan sedikit pantulan.
      spring: pressed ? MotionSprings.press : MotionSprings.release,
      child: widget.child,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
    );

    if (widget.onTap != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        child: content,
      );
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: content,
    );
  }
}
