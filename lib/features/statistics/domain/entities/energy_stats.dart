import 'package:equatable/equatable.dart';

enum StatsPeriod { hari, minggu, bulan }

class EnergyBarPoint extends Equatable {
  const EnergyBarPoint({
    required this.label,
    required this.kwh,
    required this.costRp,
  });

  final String label;
  final double kwh;
  final int costRp;

  @override
  List<Object?> get props => [label, kwh, costRp];
}

class RoomEnergyBreakdown extends Equatable {
  const RoomEnergyBreakdown({
    required this.roomName,
    required this.kwh,
    required this.percentage,
    required this.activeDevices,
  });

  final String roomName;
  final double kwh;
  final double percentage;
  final int activeDevices;

  @override
  List<Object?> get props => [roomName, kwh, percentage, activeDevices];
}

class EnergyStats extends Equatable {
  const EnergyStats({
    required this.period,
    required this.totalKwh,
    required this.estimatedCostRp,
    required this.savingPercent,
    required this.points,
    required this.roomBreakdowns,
  });

  final StatsPeriod period;
  final double totalKwh;
  final int estimatedCostRp;
  final int savingPercent;
  final List<EnergyBarPoint> points;
  final List<RoomEnergyBreakdown> roomBreakdowns;

  @override
  List<Object?> get props => [
    period,
    totalKwh,
    estimatedCostRp,
    savingPercent,
    points,
    roomBreakdowns,
  ];
}
