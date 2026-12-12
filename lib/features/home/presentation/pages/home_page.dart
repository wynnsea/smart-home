import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animation/animated_presence.dart';
import '../../../../core/animation/fade_slide_in.dart';
import '../../../../core/animation/motion.dart';
import '../../../../core/animation/shared_element.dart';
import '../../../../core/animation/spring.dart';
import '../../../../core/animation/stagger.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../device_control/presentation/bloc/ac_bloc.dart';
import '../../../device_control/presentation/pages/device_detail_page.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/room.dart';
import '../bloc/home_bloc.dart';
import '../widgets/device_card.dart';
import '../widgets/energy_card.dart';
import '../widgets/home_header.dart';
import '../widgets/room_tabs.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onNavigateTab});

  final ValueChanged<int>? onNavigateTab;

  static final SpringCurve _gridResizeCurve = SpringCurve(MotionSprings.smooth);
  static final AnimatedSwitcherLayoutBuilder _gridLayout =
      SwitcherLayouts.sizeToCurrent(
        alignment: Alignment.topCenter,
        constrainWidth: true,
      );

  Future<void> _openAcDetail(
    BuildContext context,
    Room room,
    Device device,
  ) async {
    final acBloc = context.read<AcBloc>();
    if (acBloc.state.isOn != device.isOn) {
      acBloc.add(AcPowerToggled(device.isOn));
    }
    final selectedTab = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) => DeviceDetailPage(
          deviceId: device.id,
          deviceName: device.nama,
          roomId: room.id,
        ),
      ),
    );
    if (selectedTab != null && onNavigateTab != null) {
      onNavigateTab!(selectedTab);
    }
  }

  void _toggleDevice(
    BuildContext context,
    Room room,
    Device device,
    bool nextIsOn,
  ) {
    context.read<HomeBloc>().add(
      HomeDeviceToggled(roomId: room.id, deviceId: device.id, isOn: nextIsOn),
    );
    final smartNotifEnabled =
        context.read<SettingsBloc>().state.settings?.smartNotifications ?? true;
    if (smartNotifEnabled) {
      final statusWord = nextIsOn ? 'Dinyalakan' : 'Dimatikan';
      final stateWord = nextIsOn ? 'menyala' : 'mati';
      context.read<NotificationsBloc>().add(
        NotificationTestRequested(
          title: '${device.nama} $statusWord',
          message: '${device.nama} di ${room.nama} sekarang $stateWord.',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const Center(child: AppLoadingIndicator());
          }

          if (state.status == HomeStatus.failure && state.rooms.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat data rumah pintar.',
                      style: AppTheme.cardTitle(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          context.read<HomeBloc>().add(const HomeStarted()),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final user = state.userProfile;
          final energy = state.energyUsage;
          final selectedRoom = state.selectedRoom;
          final slideDirection =
              state.selectedRoomIndex >= state.previousRoomIndex ? 1.0 : -1.0;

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
                if (user != null && energy != null)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 50),
                    child: HomeHeader(
                      userProfile: user,
                      date: energy.date,
                      onSettingsTap: () => onNavigateTab?.call(3),
                    ),
                  ),
                const SizedBox(height: 18),
                if (energy != null)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: EnergyCard(
                      energyUsage: energy,
                      onDetailTap: () => onNavigateTab?.call(1),
                    ),
                  ),
                const SizedBox(height: 20),
                if (state.rooms.isNotEmpty)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 180),
                    child: RoomTabs(
                      rooms: state.rooms,
                      selectedIndex: state.selectedRoomIndex,
                      onSelected: (index) =>
                          context.read<HomeBloc>().add(HomeRoomSelected(index)),
                    ),
                  ),
                const SizedBox(height: 16),
                if (selectedRoom != null)
                  // Layout animation: tinggi area perangkat menyesuaikan
                  // jumlah perangkat ruangan baru dengan pegas tanpa pantulan.
                  AnimatedSize(
                    duration: Motion.sizeDuration(
                      context,
                      _gridResizeCurve.settleDuration,
                    ),
                    curve: _gridResizeCurve,
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    child: AnimatedSwitcher(
                      duration: Motion.fadeDuration(
                        context,
                        MotionDurations.medium,
                      ),
                      switchInCurve: MotionCurves.enter,
                      switchOutCurve: MotionCurves.exitReversed,
                      layoutBuilder: _gridLayout,
                      transitionBuilder: (child, animation) {
                        final isIncoming =
                            child.key == ValueKey(selectedRoom.id);
                        // Struktur transisi selalu sama (geser nol saat
                        // gerak dikurangi) agar state kartu tidak dibangun
                        // ulang ketika preferensi gerak berubah.
                        final beginOffset = Motion.isReduced(context)
                            ? Offset.zero
                            : Offset(
                                (isIncoming ? 0.08 : -0.08) * slideDirection,
                                0,
                              );
                        // Grid lama yang sedang keluar tidak boleh ikut
                        // menyumbang shared element (tag bisa kembar).
                        return ExitingHeroGuard(
                          animation: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: beginOffset,
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: _DeviceGrid(
                        key: ValueKey(selectedRoom.id),
                        room: selectedRoom,
                        onDeviceTap: (device) {
                          if (device.type == DeviceType.kipas ||
                              device.type == DeviceType.ac) {
                            _openAcDetail(context, selectedRoom, device);
                          } else {
                            _toggleDevice(
                              context,
                              selectedRoom,
                              device,
                              !device.isOn,
                            );
                          }
                        },
                        onDeviceToggle: (device, isOn) {
                          _toggleDevice(context, selectedRoom, device, isOn);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DeviceGrid extends StatelessWidget {
  const _DeviceGrid({
    super.key,
    required this.room,
    required this.onDeviceTap,
    required this.onDeviceToggle,
  });

  final Room room;
  final ValueChanged<Device> onDeviceTap;
  final void Function(Device device, bool isOn) onDeviceToggle;

  @override
  Widget build(BuildContext context) {
    final devices = room.devices;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppTheme.cardSpacing;
        final cellWidth = (constraints.maxWidth - spacing) / 2;
        final minCardHeight = (cellWidth / 0.95).clamp(156.0, 210.0);
        final rowCount = (devices.length / 2).ceil();

        // Kartu masuk bertahap (stagger) setiap kali grid ruangan tampil.
        return StaggerScope(
          child: Column(
            children: List.generate(rowCount, (rowIndex) {
              final leftIndex = rowIndex * 2;
              final rightIndex = leftIndex + 1;
              final leftDevice = devices[leftIndex];
              final rightDevice = rightIndex < devices.length
                  ? devices[rightIndex]
                  : null;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex == rowCount - 1 ? 0 : spacing,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: StaggerItem(
                          index: leftIndex,
                          offset: const Offset(0, 18),
                          child: DeviceCard(
                            device: leftDevice,
                            minHeight: minCardHeight,
                            onTap: () => onDeviceTap(leftDevice),
                            onToggle: (isOn) =>
                                onDeviceToggle(leftDevice, isOn),
                          ),
                        ),
                      ),
                      const SizedBox(width: spacing),
                      Expanded(
                        child: rightDevice != null
                            ? StaggerItem(
                                index: rightIndex,
                                offset: const Offset(0, 18),
                                child: DeviceCard(
                                  device: rightDevice,
                                  minHeight: minCardHeight,
                                  onTap: () => onDeviceTap(rightDevice),
                                  onToggle: (isOn) =>
                                      onDeviceToggle(rightDevice, isOn),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
