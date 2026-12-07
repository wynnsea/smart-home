import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/fade_slide_in.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../notifications/domain/entities/notification_item.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import '../../domain/entities/smart_settings.dart';
import '../bloc/settings_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _sceneMeta = [
    (
      scene: SmartScene.santai,
      label: 'Mode Santai',
      subtitle: 'Lampu & kipas nyaman',
      icon: Icons.weekend_rounded,
    ),
    (
      scene: SmartScene.tidur,
      label: 'Mode Tidur',
      subtitle: 'Tumblr & kipas kamar',
      icon: Icons.nightlight_round,
    ),
    (
      scene: SmartScene.pergi,
      label: 'Mode Pergi',
      subtitle: 'Hemat maksimal',
      icon: Icons.directions_walk_rounded,
    ),
    (
      scene: SmartScene.hemat,
      label: 'Mode Hemat',
      subtitle: 'Prioritas daya rendah',
      icon: Icons.eco_rounded,
    ),
  ];

  void _showMembersSheet(BuildContext context, List<HomeMember> members) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: LiquidGlassContainer(
            tone: LiquidGlassTone.light,
            borderRadius: 28,
            blurSigma: 28,
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Anggota Rumah',
                    style: AppTheme.cardTitle(sheetContext),
                  ),
                  const SizedBox(height: 14),
                  ...members.map(
                    (member) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: AppColors.dark,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              member.initials,
                              style: const TextStyle(
                                color: AppColors.surface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.name,
                                  style: AppTheme.cardTitle(sheetContext),
                                ),
                                Text(
                                  member.role,
                                  style: AppTheme.subtitle(sheetContext),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: LiquidGlassContainer(
            tone: LiquidGlassTone.light,
            borderRadius: 28,
            blurSigma: 28,
            padding: const EdgeInsets.all(22),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 64, color: AppColors.dark),
                  const SizedBox(height: 12),
                  Text(
                    'Smart Home',
                    style: AppTheme.greeting(sheetContext),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Versi 1.0.0 • Liquid Glass Edition',
                    style: AppTheme.subtitle(sheetContext),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pusat kendali rumah pintar dengan pemantauan energi real-time, otomatisasi ruangan, dan keamanan terpadu.',
                    textAlign: TextAlign.center,
                    style: AppTheme.subtitle(sheetContext),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalDevices = context.select<HomeBloc, int>(
      (bloc) =>
          bloc.state.rooms.fold<int>(0, (sum, r) => sum + r.devices.length),
    );
    final activeDevices = context.select<HomeBloc, int>(
      (bloc) => bloc.state.rooms.fold<int>(
        0,
        (sum, r) => sum + r.devices.where((d) => d.isOn).length,
      ),
    );

    return SafeArea(
      bottom: false,
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final settings = state.settings;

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
                  child: Text(
                    'Pengaturan',
                    style: AppTheme.greeting(context).copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: LiquidGlassContainer(
                    tone: LiquidGlassTone.dark,
                    borderRadius: AppTheme.cardRadius,
                    blurSigma: 26,
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface.withValues(alpha: 0.25),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const AppLogo(
                            size: 32,
                            color: AppColors.surface,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'wynnsea',
                                style: AppTheme.greeting(context)
                                    .copyWith(color: AppColors.surface),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'wynnsea@smarthome.id',
                                style: AppTheme.subtitle(
                                  context,
                                  color: AppColors.surface.withValues(
                                    alpha: 0.68,
                                  ),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$activeDevices/$totalDevices perangkat aktif',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (settings == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: AppLoadingIndicator()),
                  )
                else ...[
                  const SizedBox(height: 20),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: Text(
                      'Skenario Cepat',
                      style: AppTheme.cardTitle(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 150),
                    child: Column(
                      children: [
                        for (var row = 0; row < 2; row++) ...[
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var col = 0; col < 2; col++) ...[
                                  if (col == 1) const SizedBox(width: 12),
                                  Expanded(
                                    child: _SceneGlassTile(
                                      label: _sceneMeta[row * 2 + col].label,
                                      subtitle:
                                          _sceneMeta[row * 2 + col].subtitle,
                                      icon: _sceneMeta[row * 2 + col].icon,
                                      isSelected:
                                          settings.activeScene ==
                                          _sceneMeta[row * 2 + col].scene,
                                      onTap: () {
                                        final meta = _sceneMeta[row * 2 + col];
                                        context.read<SettingsBloc>().add(
                                          SettingsSceneSelected(meta.scene),
                                        );
                                        context.read<HomeBloc>().add(
                                          HomeSceneApplied(meta.scene.name),
                                        );
                                        if (settings.smartNotifications) {
                                          context.read<NotificationsBloc>().add(
                                            NotificationTestRequested(
                                              title: '${meta.label} Diaktifkan',
                                              message:
                                                  'Skenario rumah diubah ke ${meta.label} (${meta.subtitle}).',
                                              category: NotificationCategory
                                                  .perangkat,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (row == 0) const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 190),
                    child: Text(
                      'Jadwal Otomatis',
                      style: AppTheme.cardTitle(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 220),
                    child: LiquidGlassContainer(
                      tone: LiquidGlassTone.light,
                      borderRadius: AppTheme.cardRadius,
                      blurSigma: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: List.generate(settings.schedules.length, (
                          index,
                        ) {
                          final schedule = settings.schedules[index];
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: schedule.isActive
                                            ? AppColors.dark
                                            : AppColors.iconBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        schedule.timeLabel,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: schedule.isActive
                                                  ? AppColors.accent
                                                  : AppColors.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            schedule.title,
                                            style: AppTheme.cardTitle(context),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            schedule.description,
                                            style: AppTheme.subtitle(context),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AppSwitch(
                                      value: schedule.isActive,
                                      semanticLabel: 'Jadwal ${schedule.title}',
                                      onChanged: (value) {
                                        context.read<SettingsBloc>().add(
                                          SettingsScheduleToggled(
                                            scheduleId: schedule.id,
                                            isActive: value,
                                          ),
                                        );
                                        if (settings.smartNotifications) {
                                          context.read<NotificationsBloc>().add(
                                            NotificationTestRequested(
                                              title:
                                                  'Jadwal ${schedule.title} ${value ? "Aktif" : "Nonaktif"}',
                                              message:
                                                  'Jadwal otomatis pukul ${schedule.timeLabel} telah diperbarui.',
                                              category: NotificationCategory
                                                  .perangkat,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              if (index < settings.schedules.length - 1)
                                Divider(
                                  height: 1,
                                  color: AppColors.dark.withValues(alpha: 0.08),
                                ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 250),
                    child: Text(
                      'Preferensi Sistem',
                      style: AppTheme.cardTitle(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 280),
                    child: LiquidGlassContainer(
                      tone: LiquidGlassTone.light,
                      borderRadius: AppTheme.cardRadius,
                      blurSigma: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          _PreferenceToggleRow(
                            icon: Icons.notifications_active_outlined,
                            title: 'Notifikasi Cerdas',
                            subtitle: 'Peringatan perangkat & energi',
                            value: settings.smartNotifications,
                            onChanged: (val) =>
                                context.read<SettingsBloc>().add(
                                  SettingsPreferenceToggled(
                                    smartNotifications: val,
                                  ),
                                ),
                          ),
                          _glassDivider(),
                          _PreferenceToggleRow(
                            icon: Icons.eco_outlined,
                            title: 'Mode Hemat Otomatis',
                            subtitle: 'Optimalkan kipas & lampu saat kosong',
                            value: settings.autoEcoMode,
                            onChanged: (val) =>
                                context.read<SettingsBloc>().add(
                                  SettingsPreferenceToggled(autoEcoMode: val),
                                ),
                          ),
                          _glassDivider(),
                          _PreferenceToggleRow(
                            icon: Icons.fingerprint_rounded,
                            title: 'Kunci Sidik Jari',
                            subtitle: 'Verifikasi cepat saat membuka aplikasi',
                            value: settings.fingerprintLock,
                            onChanged: (val) =>
                                context.read<SettingsBloc>().add(
                                  SettingsPreferenceToggled(
                                    fingerprintLock: val,
                                  ),
                                ),
                          ),
                          _glassDivider(),
                          _PreferenceToggleRow(
                            icon: Icons.sync_rounded,
                            title: 'Sinkronisasi Otomatis',
                            subtitle: 'Perbarui status perangkat di latar',
                            value: settings.autoSync,
                            onChanged: (val) => context
                                .read<SettingsBloc>()
                                .add(SettingsPreferenceToggled(autoSync: val)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 310),
                    child: LiquidGlassContainer(
                      tone: LiquidGlassTone.light,
                      borderRadius: AppTheme.cardRadius,
                      blurSigma: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          _ActionRow(
                            icon: Icons.group_outlined,
                            title: 'Anggota Rumah',
                            trailingText: '${settings.members.length} orang',
                            onTap: () =>
                                _showMembersSheet(context, settings.members),
                          ),
                          _glassDivider(),
                          _ActionRow(
                            icon: Icons.info_outline_rounded,
                            title: 'Tentang Aplikasi',
                            trailingText: 'v1.0.0',
                            onTap: () => _showAboutSheet(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _glassDivider() {
    return Divider(height: 1, color: AppColors.dark.withValues(alpha: 0.08));
  }
}

class _SceneGlassTile extends StatelessWidget {
  const _SceneGlassTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: LiquidGlassContainer(
        tone: isSelected ? LiquidGlassTone.dark : LiquidGlassTone.light,
        borderRadius: 22,
        blurSigma: 20,
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.surface.withValues(alpha: 0.16)
                    : AppColors.surface.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 18,
                color: isSelected ? AppColors.accent : AppColors.dark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: AppTheme.cardTitle(
                context,
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTheme.subtitle(
                context,
                color: isSelected
                    ? AppColors.surface.withValues(alpha: 0.68)
                    : AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceToggleRow extends StatelessWidget {
  const _PreferenceToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.dark),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.cardTitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: AppTheme.subtitle(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppSwitch(value: value, onChanged: onChanged, semanticLabel: title),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.trailingText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.dark),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.cardTitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(trailingText, style: AppTheme.subtitle(context)),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
