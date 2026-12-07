import 'package:equatable/equatable.dart';

enum DeviceType {
  lampu,
  lampuTumblr,
  tv,
  ac,
  speaker,
  kulkas,
  riceCooker,
  kipas,
  tirai,
  pengharum,
  waterHeater,
}

class Device extends Equatable {
  const Device({
    required this.id,
    required this.nama,
    required this.jumlah,
    required this.type,
    required this.isOn,
    this.favorit = false,
  });

  final String id;
  final String nama;
  final String jumlah;
  final DeviceType type;
  final bool isOn;
  final bool favorit;

  Device copyWith({bool? isOn, bool? favorit}) {
    return Device(
      id: id,
      nama: nama,
      jumlah: jumlah,
      type: type,
      isOn: isOn ?? this.isOn,
      favorit: favorit ?? this.favorit,
    );
  }

  @override
  List<Object?> get props => [id, nama, jumlah, type, isOn, favorit];
}
