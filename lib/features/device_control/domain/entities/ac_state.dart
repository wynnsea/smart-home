import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/device.dart';

enum AcMode { otomatis, ayun }

class RelatedDevice extends Equatable {
  const RelatedDevice({
    required this.id,
    required this.nama,
    required this.statusText,
    required this.type,
    required this.isOn,
  });

  final String id;
  final String nama;
  final String statusText;
  final DeviceType type;
  final bool isOn;

  RelatedDevice copyWith({bool? isOn, String? statusText}) {
    return RelatedDevice(
      id: id,
      nama: nama,
      statusText: statusText ?? this.statusText,
      type: type,
      isOn: isOn ?? this.isOn,
    );
  }

  @override
  List<Object?> get props => [id, nama, statusText, type, isOn];
}

class AcDeviceState extends Equatable {
  const AcDeviceState({
    required this.isOn,
    required this.suhu,
    required this.mode,
    this.relatedDevices = const [],
  });

  final bool isOn;
  final int suhu;
  final AcMode mode;
  final List<RelatedDevice> relatedDevices;

  AcDeviceState copyWith({
    bool? isOn,
    int? suhu,
    AcMode? mode,
    List<RelatedDevice>? relatedDevices,
  }) {
    return AcDeviceState(
      isOn: isOn ?? this.isOn,
      suhu: suhu ?? this.suhu,
      mode: mode ?? this.mode,
      relatedDevices: relatedDevices ?? this.relatedDevices,
    );
  }

  @override
  List<Object?> get props => [isOn, suhu, mode, relatedDevices];
}
