import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = MotionDurations.long,
    this.offsetY = 24,
    this.curve = MotionCurves.enter,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final Curve curve;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.isReduced(context)) {
      _started = true;
      _delayTimer?.cancel();
      _controller.value = 1;
      return;
    }
    // Tab IndexedStack yang tersembunyi menunda animasi masuknya sampai
    // tab itu dibuka, agar animasinya tidak selesai tanpa terlihat.
    if (_started || !Visibility.of(context)) return;
    _started = true;

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      // Animasi masuk bersifat dekoratif: konten tetap terbaca pembaca layar.
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: _animation,
        child: widget.child,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - _animation.value)),
            child: child,
          );
        },
      ),
    );
  }
}
