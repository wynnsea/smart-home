import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/motion.dart';
import '../../../../core/animation/spring.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/room.dart';

class RoomTabs extends StatefulWidget {
  const RoomTabs({
    super.key,
    required this.rooms,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<Room> rooms;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<RoomTabs> createState() => _RoomTabsState();
}

class _RoomTabsState extends State<RoomTabs> {
  final GlobalKey _stackKey = GlobalKey();
  late List<GlobalKey> _tabKeys;
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;
  bool _hasMeasured = false;

  @override
  void initState() {
    super.initState();
    _tabKeys = List.generate(widget.rooms.length, (_) => GlobalKey());
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  @override
  void didUpdateWidget(covariant RoomTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rooms.length != widget.rooms.length) {
      _tabKeys = List.generate(widget.rooms.length, (_) => GlobalKey());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  void _updateIndicator() {
    if (!mounted ||
        widget.selectedIndex < 0 ||
        widget.selectedIndex >= _tabKeys.length) {
      return;
    }

    final stackContext = _stackKey.currentContext;
    final tabContext = _tabKeys[widget.selectedIndex].currentContext;
    if (stackContext == null || tabContext == null) return;

    final stackBox = stackContext.findRenderObject() as RenderBox?;
    final tabBox = tabContext.findRenderObject() as RenderBox?;
    if (stackBox == null || tabBox == null || !tabBox.hasSize) return;

    final offset = tabBox.localToGlobal(Offset.zero, ancestor: stackBox);
    final targetLeft = offset.dx;
    final targetWidth = tabBox.size.width;

    if (!_hasMeasured ||
        (_indicatorLeft - targetLeft).abs() > 0.5 ||
        (_indicatorWidth - targetWidth).abs() > 0.5) {
      setState(() {
        _indicatorLeft = targetLeft;
        _indicatorWidth = targetWidth;
        _hasMeasured = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      tone: LiquidGlassTone.subtle,
      borderRadius: 22,
      blurSigma: 18,
      padding: const EdgeInsets.all(4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Stack(
          key: _stackKey,
          children: [
            if (_hasMeasured)
              // Indikator meregang ke tab tujuan lalu menyusut (dua pegas).
              LiquidIndicator(
                left: _indicatorLeft,
                top: 0,
                bottom: 0,
                width: _indicatorWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.surface.withValues(alpha: 0.94),
                        AppColors.surface.withValues(alpha: 0.72),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.surface.withValues(alpha: 0.98),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.dark.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            Row(
              children: List.generate(widget.rooms.length, (index) {
                final room = widget.rooms[index];
                final isSelected = index == widget.selectedIndex;
                return Padding(
                  padding: EdgeInsets.only(
                    right: index == widget.rooms.length - 1 ? 0 : 4,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: _tabKeys[index],
                      onTap: () => widget.onSelected(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        child: AnimatedDefaultTextStyle(
                          duration: Motion.fadeDuration(
                            context,
                            const Duration(milliseconds: 220),
                          ),
                          curve: MotionCurves.enter,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(
                                fontSize: 13.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                          child: Text(room.nama),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
