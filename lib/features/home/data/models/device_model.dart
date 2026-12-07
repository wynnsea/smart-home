import '../../domain/entities/device.dart';

class DeviceModel extends Device {
  const DeviceModel({
    required super.id,
    required super.nama,
    required super.jumlah,
    required super.type,
    required super.isOn,
    super.favorit,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String;
    final parsedType = DeviceType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => DeviceType.lampu,
    );

    return DeviceModel(
      id: json['id'] as String,
      nama: json['nama'] as String,
      jumlah: json['jumlah'] as String,
      type: parsedType,
      isOn: json['isOn'] as bool,
      favorit: (json['favorit'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'jumlah': jumlah,
      'type': type.name,
      'isOn': isOn,
      'favorit': favorit,
    };
  }

  @override
  DeviceModel copyWith({bool? isOn, bool? favorit}) {
    return DeviceModel(
      id: id,
      nama: nama,
      jumlah: jumlah,
      type: type,
      isOn: isOn ?? this.isOn,
      favorit: favorit ?? this.favorit,
    );
  }
}
