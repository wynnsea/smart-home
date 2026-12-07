import 'package:equatable/equatable.dart';

import 'device.dart';

class Room extends Equatable {
  const Room({required this.id, required this.nama, required this.devices});

  final String id;
  final String nama;
  final List<Device> devices;

  Room copyWith({List<Device>? devices}) {
    return Room(id: id, nama: nama, devices: devices ?? this.devices);
  }

  @override
  List<Object?> get props => [id, nama, devices];
}
