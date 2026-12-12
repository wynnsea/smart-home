import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/fade_slide_in.dart';
import '../../../../core/animation/pressable_scale.dart';
import '../../../../core/animation/stagger.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/liquid_glass.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../bloc/ac_bloc.dart';
import '../widgets/device_list_tile.dart';
import '../widgets/temperature_panel.dart';

class DeviceDetailPage extends StatelessWidget {
  const DeviceDetailPage({
    super.key,
    required this.deviceId,
    this.deviceName = 'Kipas Angin',
    this.roomId,
  });

  final String deviceId;
  final String deviceName;
  final String? roomId;

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<NotificationsBloc, int>(
      (bloc) => bloc.state.unreadCount,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
          child: PressableScale(
            child: LiquidGlassContainer(
              tone: LiquidGlassTone.light,
              borderRadius: 22,
              blurSigma: 18,
              onTap: () => Navigator.of(context).pop(),
              child: const Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppColors.dark,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          deviceName,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 6, bottom: 6),
            child: PressableScale(
              child: LiquidGlassContainer(
                tone: LiquidGlassTone.light,
                borderRadius: 22,
                blurSigma: 18,
                onTap: () => Navigator.of(context).pop(3),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Icon(
                      Icons.settings_rounded,
                      size: 20,
                      color: AppColors.dark,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<AcBloc, AcState>(
            builder: (context, state) {
              if (state.status == AcStatus.initial ||
                  state.status == AcStatus.loading) {
                return const Center(child: AppLoadingIndicator());
              }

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
                      delay: const Duration(milliseconds: 60),
                      child: TemperaturePanel(
                        deviceId: deviceId,
                        title: deviceName,
                        isOn: state.isOn,
                        suhu: state.suhu,
                        mode: state.mode,
                        onPowerChanged: (isOn) {
                          context.read<AcBloc>().add(AcPowerToggled(isOn));
                          if (roomId != null) {
                            context.read<HomeBloc>().add(
                              HomeDeviceToggled(
                                roomId: roomId!,
                                deviceId: deviceId,
                                isOn: isOn,
                              ),
                            );
                          }
                          final smartNotif =
                              context
                                  .read<SettingsBloc>()
                                  .state
                                  .settings
                                  ?.smartNotifications ??
                              true;
                          if (smartNotif) {
                            context.read<NotificationsBloc>().add(
                              NotificationTestRequested(
                                title:
                                    '$deviceName ${isOn ? "Dinyalakan" : "Dimatikan"}',
                                message:
                                    '$deviceName sekarang ${isOn ? "menyala" : "mati"}.',
                              ),
                            );
                          }
                        },
                        onTemperatureChanged: (value) {
                          context.read<AcBloc>().add(
                            AcTemperatureChanged(value),
                          );
                        },
                        onModeSelected: (mode) {
                          context.read<AcBloc>().add(AcModeSelected(mode));
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    StaggerScope(
                      initialDelay: const Duration(milliseconds: 140),
                      interval: const Duration(milliseconds: 70),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.relatedDevices.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final relatedDevice = state.relatedDevices[index];
                          return StaggerItem(
                            index: index,
                            offset: const Offset(0, 18),
                            child: DeviceListTile(
                              device: relatedDevice,
                              onToggle: (isOn) {
                                context.read<AcBloc>().add(
                                  AcRelatedDeviceToggled(
                                    deviceId: relatedDevice.id,
                                    isOn: isOn,
                                  ),
                                );
                                final smartNotif =
                                    context
                                        .read<SettingsBloc>()
                                        .state
                                        .settings
                                        ?.smartNotifications ??
                                    true;
                                if (smartNotif) {
                                  context.read<NotificationsBloc>().add(
                                    NotificationTestRequested(
                                      title:
                                          '${relatedDevice.nama} ${isOn ? "Dinyalakan" : "Dimatikan"}',
                                      message:
                                          '${relatedDevice.nama} sekarang ${isOn ? "menyala" : "mati"}.',
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        unreadNotificationCount: unreadCount,
        onTap: (index) => Navigator.of(context).pop(index),
      ),
    );
  }
}
