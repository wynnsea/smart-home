import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/fade_slide_in.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../domain/entities/notification_item.dart';
import '../bloc/notifications_bloc.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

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
                FadeSlideIn(
                  delay: const Duration(milliseconds: 40),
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
                            Text(
                              state.unreadCount > 0
                                  ? '${state.unreadCount} belum dibaca'
                                  : 'Semua notifikasi sudah dibaca',
                              style: AppTheme.subtitle(context),
                            ),
                          ],
                        ),
                      ),
                      if (state.unreadCount > 0)
                        PressableScale(
                          child: LiquidGlassContainer(
                            tone: LiquidGlassTone.light,
                            borderRadius: 20,
                            blurSigma: 18,
                            onTap: () => context.read<NotificationsBloc>().add(
                              const NotificationsAllReadRequested(),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Text(
                              'Tandai dibaca',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.dark,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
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
                              onTap: () => context
                                  .read<NotificationsBloc>()
                                  .add(NotificationsCategorySelected(category)),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              child: Text(
                                _categoryLabel(category),
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.surface
                                          : AppColors.textPrimary,
                                    ),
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
                else if (filtered.isEmpty)
                  LiquidGlassContainer(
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
                  )
                else
                  ...List.generate(filtered.length, (index) {
                    final item = filtered[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == filtered.length - 1 ? 0 : 12,
                      ),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 120 + index * 50),
                        offsetY: 16,
                        child: _NotificationGlassCard(
                          item: item,
                          icon: _categoryIcon(item.category),
                          onTap: () => context.read<NotificationsBloc>().add(
                            NotificationReadRequested(item.id),
                          ),
                          onRemove: () => context.read<NotificationsBloc>().add(
                            NotificationRemoved(item.id),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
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
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: unread
                    ? AppColors.dark
                    : AppColors.surface.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 20,
                color: unread ? AppColors.accent : AppColors.textSecondary,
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
                      if (unread) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.accentDeep,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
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
