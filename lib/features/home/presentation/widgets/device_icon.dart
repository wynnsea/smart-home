import 'package:material_ui/material_ui.dart';

import '../../domain/entities/device.dart';

IconData deviceTypeIcon(DeviceType type) {
  return switch (type) {
    DeviceType.lampu => Icons.lightbulb_outline_rounded,
    DeviceType.lampuTumblr => Icons.auto_awesome_rounded,
    DeviceType.tv => Icons.tv_rounded,
    DeviceType.ac => Icons.ac_unit_rounded,
    DeviceType.speaker => Icons.speaker_rounded,
    DeviceType.kulkas => Icons.kitchen_rounded,
    DeviceType.riceCooker => Icons.rice_bowl_rounded,
    DeviceType.kipas => Icons.air_rounded,
    DeviceType.tirai => Icons.blinds_rounded,
    DeviceType.pengharum => Icons.spa_rounded,
    DeviceType.waterHeater => Icons.water_drop_rounded,
  };
}
