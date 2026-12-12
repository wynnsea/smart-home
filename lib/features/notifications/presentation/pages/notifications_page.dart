import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/animated_presence.dart';
import '../../../../core/animation/morph_button.dart';
import '../../../../core/animation/motion.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/animation/rolling_number.dart';
import '../../../../core/animation/stagger.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/notification_item.dart';
import '../bloc/notifications_bloc.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const _headerSlot = 0;
  static const _chipsSlot = 1;
  static const _firstItemSlot = 2;

  static String _categoryLabel(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.semua => 'Semua',
      NotificationCategory.keamanan => 'Keamanan',
      NotificationCategory.energi => 'Energi',
      NotificationCategory.perangkat => 'Perangkat',
    };
  }

  static IconData _categoryIcon(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.keamanan => Icons.shield_outlined,
      NotificationCategory.energi => Icons.bolt_rounded,
      NotificationCategory.perangkat => Icons.devices_other_rounded,
      NotificationCategory.semua => Icons.notifications_none_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      // Header, chip, dan kartu masuk bertahap saat tab pertama kali dibuka.
      child: StaggerScope(
        initialDelay: const Duration(milliseconds: 40),
        interval: const Duration(milliseconds: 50),
        child: BlocBuilder<NotificationsBloc, NotificationsState>(
          builder: (context, state) {
            final filtered = state.filteredItems;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                14,
                AppTheme.pagePadding,
                108,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StaggerItem(
                    index: _headerSlot,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Notifikasi',
                                style: AppTheme.greeting(context)
                                    .copyWith(fontSize: 22),
                              ),
                              const SizedBox(height: 2),
                              _UnreadSummary(unreadCount: state.unreadCount),
                            ],
                          ),
                        ),
                        _MarkAllReadAction(
                          unreadCount: state.unreadCount,
                          onPressed: () => context
                              .read<NotificationsBloc>()
                              .add(const NotificationsAllReadRequested()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StaggerItem(
                    index: _chipsSlot,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: NotificationCategory.values.map((category) {
                          final isSelected = category == state.selectedCategory;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: PressableScale(
                              child: LiquidGlassContainer(
                                tone: isSelected
                                    ? LiquidGlassTone.dark
                                    : LiquidGlassTone.light,
                                borderRadius: 20,
                                blurSigma: 18,
                                onTap: () =>
                                    context.read<NotificationsBloc>().add(
                                      NotificationsCategorySelected(category),
                                    ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 9,
                                ),
                                child: AnimatedDefaultTextStyle(
                                  duration: Motion.fadeDuration(
                                    context,
                                    MotionDurations.short,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium!
                                      .copyWith(
                                        fontSize: 12.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.surface
                                            : AppColors.textPrimary,
                                      ),
                                  child: Text(_categoryLabel(category)),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.status == NotificationsStatus.loading &&
                      state.items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: AppLoadingIndicator()),
                    )
                  else
                    // Exit + layout animation: kartu yang dihapus/terfilter
                    // bergeser keluar lalu ruangnya menutup sehingga kartu di
                    // bawahnya merapat mulus; kartu baru membuka ruang lalu
                    // muncul.
                    AnimatedPresenceList(
                      itemSpacing: 12,
                      children: [
                        if (filtered.isEmpty)
                          const KeyedSubtree(
                            key: ValueKey('empty'),
                            child: StaggerItem(
                              index: _firstItemSlot,
                              offset: Offset(0, 16),
                              child: _EmptyNotificationsCard(),
                            ),
                          )
                        else
                          for (final (index, item) in filtered.indexed)
                            StaggerItem(
                              key: ValueKey(item.id),
                              index: _firstItemSlot + index,
                              offset: const Offset(0, 16),
                              child: _NotificationGlassCard(
                                item: item,
                                icon: _categoryIcon(item.category),
                                onTap: () => context
                                    .read<NotificationsBloc>()
                                    .add(NotificationReadRequested(item.id)),
                                onRemove: () => context
                                    .read<NotificationsBloc>()
                                    .add(NotificationRemoved(item.id)),
                              ),
                            ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// "N belum dibaca" dengan angka yang bergulung; saat N menjadi 0 kalimatnya
/// bergulung berganti ke "Semua notifikasi sudah dibaca".
class _UnreadSummary extends StatelessWidget {
  const _UnreadSummary({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final style = AppTheme.subtitle(context);
    final hasUnread = unreadCount > 0;
    final reduced = Motion.isReduced(context);

    return ClipRect(
      child: AnimatedSwitcher(
        duration: Motion.fadeDuration(context, MotionDurations.medium),
        switchInCurve: MotionCurves.enter,
        switchOutCurve: MotionCurves.exitReversed,
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          if (reduced) return FadeTransition(opacity: animation, child: child);
          final incoming = child.key == ValueKey(hasUnread);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0, incoming ? 0.7 : -0.7),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: hasUnread
            ? KeyedSubtree(
                key: const ValueKey(true),
                child: RollingNumber(
                  value: unreadCount,
                  suffix: ' belum dibaca',
                  style: style,
                ),
              )
            : Text(
                'Semua notifikasi sudah dibaca',
                key: const ValueKey(false),
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
      ),
    );
  }
}

/// Tombol "Tandai dibaca" yang ber-morph menjadi tanda centang setelah
/// ditekan, lalu menyusut keluar. Muncul kembali (dengan pantulan) bila ada
/// notifikasi baru yang belum dibaca.
class _MarkAllReadAction extends StatefulWidget {
  const _MarkAllReadAction({
    required this.unreadCount,
    required this.onPressed,
  });

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  State<_MarkAllReadAction> createState() => _MarkAllReadActionState();
}

class _MarkAllReadActionState extends State<_MarkAllReadAction> {
  static const _successHold = Duration(milliseconds: 900);

  MorphButtonStatus _status = MorphButtonStatus.idle;
  bool _dismissed = false;
  Timer? _holdTimer;

  bool get _visible =>
      !_dismissed &&
      (widget.unreadCount > 0 || _status == MorphButtonStatus.success);

  @override
  void didUpdateWidget(covariant _MarkAllReadAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newUnreadArrived =
        widget.unreadCount > 0 && widget.unreadCount > oldWidget.unreadCount;
    if (newUnreadArrived && (_dismissed || _holdTimer == null)) {
      _reset();
    }
  }

  void _reset() {
    _holdTimer?.cancel();
    _holdTimer = null;
    _status = MorphButtonStatus.idle;
    _dismissed = false;
  }

  void _handlePressed() {
    widget.onPressed();
    setState(() => _status = MorphButtonStatus.success);
    _holdTimer = Timer(_successHold, () {
      if (!mounted) return;
      setState(() {
        _holdTimer = null;
        if (widget.unreadCount > 0) {
          // Belum berhasil (atau sudah ada notifikasi baru): tetap tampil.
          _status = MorphButtonStatus.idle;
        } else {
          _dismissed = true;
        }
      });
    });
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedVisibility(
      visible: _visible,
      axis: Axis.horizontal,
      alignment: AlignmentDirectional.centerEnd,
      exitDuration: MotionDurations.medium,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8),
        child: MorphButton(
          label: 'Tandai dibaca',
          status: _status,
          height: 34,
          horizontalPadding: 12,
          background: AppColors.surface.withValues(alpha: 0.72),
          foreground: AppColors.dark,
          borderColor: AppColors.surface.withValues(alpha: 0.95),
          textStyle: Theme.of(context).textTheme.labelSmall,
          onPressed: _handlePressed,
        ),
      ),
    );
  }
}

class _EmptyNotificationsCard extends StatelessWidget {
  const _EmptyNotificationsCard();

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      tone: LiquidGlassTone.light,
      borderRadius: AppTheme.cardRadius,
      blurSigma: 20,
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.notifications_off_outlined,
              size: 38,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 10),
            Text(
              'Belum ada notifikasi di kategori ini',
              style: AppTheme.subtitle(context),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationGlassCard extends StatelessWidget {
  const _NotificationGlassCard({
    required this.item,
    required this.icon,
    required this.onTap,
    required this.onRemove,
  });

  final NotificationItem item;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;
    final colorDuration = Motion.fadeDuration(context, MotionDurations.medium);

    return PressableScale(
      child: LiquidGlassContainer(
        tone: unread ? LiquidGlassTone.light : LiquidGlassTone.subtle,
        borderRadius: 24,
        blurSigma: 22,
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: colorDuration,
              curve: MotionCurves.enter,
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: unread
                    ? AppColors.dark
                    : AppColors.surface.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: unread ? AppColors.accent : AppColors.textSecondary,
                ),
                duration: colorDuration,
                builder: (context, color, _) =>
                    Icon(icon, size: 20, color: color),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTheme.cardTitle(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Titik "belum dibaca" mengecil keluar saat dibaca.
                      AnimatedVisibility(
                        visible: unread,
                        axis: Axis.horizontal,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accentDeep,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message,
                    style: AppTheme.subtitle(context),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.timeAgo,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ),
                      InkWell(
                        onTap: onRemove,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            'Hapus',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
