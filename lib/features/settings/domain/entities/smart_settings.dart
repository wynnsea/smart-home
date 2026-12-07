import 'package:equatable/equatable.dart';

enum SmartScene { santai, tidur, pergi, hemat }

class SmartSchedule extends Equatable {
  const SmartSchedule({
    required this.id,
    required this.title,
    required this.timeLabel,
    required this.description,
    required this.isActive,
  });

  final String id;
  final String title;
  final String timeLabel;
  final String description;
  final bool isActive;

  SmartSchedule copyWith({bool? isActive}) {
    return SmartSchedule(
      id: id,
      title: title,
      timeLabel: timeLabel,
      description: description,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, title, timeLabel, description, isActive];
}

class HomeMember extends Equatable {
  const HomeMember({
    required this.name,
    required this.role,
    required this.initials,
  });

  final String name;
  final String role;
  final String initials;

  @override
  List<Object?> get props => [name, role, initials];
}

class SmartSettings extends Equatable {
  const SmartSettings({
    required this.activeScene,
    required this.smartNotifications,
    required this.autoEcoMode,
    required this.fingerprintLock,
    required this.autoSync,
    required this.schedules,
    required this.members,
  });

  final SmartScene activeScene;
  final bool smartNotifications;
  final bool autoEcoMode;
  final bool fingerprintLock;
  final bool autoSync;
  final List<SmartSchedule> schedules;
  final List<HomeMember> members;

  SmartSettings copyWith({
    SmartScene? activeScene,
    bool? smartNotifications,
    bool? autoEcoMode,
    bool? fingerprintLock,
    bool? autoSync,
    List<SmartSchedule>? schedules,
    List<HomeMember>? members,
  }) {
    return SmartSettings(
      activeScene: activeScene ?? this.activeScene,
      smartNotifications: smartNotifications ?? this.smartNotifications,
      autoEcoMode: autoEcoMode ?? this.autoEcoMode,
      fingerprintLock: fingerprintLock ?? this.fingerprintLock,
      autoSync: autoSync ?? this.autoSync,
      schedules: schedules ?? this.schedules,
      members: members ?? this.members,
    );
  }

  @override
  List<Object?> get props => [
    activeScene,
    smartNotifications,
    autoEcoMode,
    fingerprintLock,
    autoSync,
    schedules,
    members,
  ];
}
