import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'app_logo.dart';
import 'liquid_glass.dart';

/// Indikator loading kustom dengan logo Smart Home di dalam kapsul Liquid Glass.
class AppLoadingIndicator extends StatefulWidget {
  const AppLoadingIndicator({
    super.key,
    this.label = 'Memuat...',
    this.logoSize = 36,
  });

  final String? label;
  final double logoSize;

  @override
  State<AppLoadingIndicator> createState() => _AppLoadingIndicatorState();
}

class _AppLoadingIndicatorState extends State<AppLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _scale = Tween<double>(begin: 0.92, end: 1.06).animate(curved);
    _opacity = Tween<double>(begin: 0.65, end: 1.0).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 1.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scale.value,
              child: Opacity(opacity: _opacity.value, child: child),
            );
          },
          child: LiquidGlassContainer(
            tone: LiquidGlassTone.light,
            borderRadius: 28,
            blurSigma: 20,
            padding: const EdgeInsets.all(18),
            child: AppLogo(size: widget.logoSize, color: AppColors.dark),
          ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.label!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
