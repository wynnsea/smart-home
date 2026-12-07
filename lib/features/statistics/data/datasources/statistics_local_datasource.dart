import '../../domain/entities/energy_stats.dart';

abstract interface class StatisticsLocalDataSource {
  Future<EnergyStats> getEnergyStats(StatsPeriod period);
}

class StatisticsLocalDataSourceImpl implements StatisticsLocalDataSource {
  const StatisticsLocalDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 220),
  });

  final Duration simulatedDelay;

  @override
  Future<EnergyStats> getEnergyStats(StatsPeriod period) async {
    await Future<void>.delayed(simulatedDelay);
    return switch (period) {
      StatsPeriod.hari => const EnergyStats(
        period: StatsPeriod.hari,
        totalKwh: 6.4,
        estimatedCostRp: 9600,
        savingPercent: 15,
        points: [
          EnergyBarPoint(label: '04', kwh: 0.7, costRp: 1050),
          EnergyBarPoint(label: '08', kwh: 0.9, costRp: 1350),
          EnergyBarPoint(label: '12', kwh: 1.4, costRp: 2100),
          EnergyBarPoint(label: '16', kwh: 1.1, costRp: 1650),
          EnergyBarPoint(label: '20', kwh: 1.7, costRp: 2550),
          EnergyBarPoint(label: '24', kwh: 0.6, costRp: 900),
        ],
        roomBreakdowns: [
          RoomEnergyBreakdown(
            roomName: 'Ruang Tamu',
            kwh: 1.8,
            percentage: 0.28,
            activeDevices: 1,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar 1',
            kwh: 1.9,
            percentage: 0.30,
            activeDevices: 2,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar 2',
            kwh: 0.8,
            percentage: 0.13,
            activeDevices: 0,
          ),
          RoomEnergyBreakdown(
            roomName: 'Teras',
            kwh: 1.0,
            percentage: 0.16,
            activeDevices: 2,
          ),
          RoomEnergyBreakdown(
            roomName: 'Dapur',
            kwh: 0.6,
            percentage: 0.09,
            activeDevices: 1,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar Mandi',
            kwh: 0.3,
            percentage: 0.04,
            activeDevices: 0,
          ),
        ],
      ),
      StatsPeriod.minggu => const EnergyStats(
        period: StatsPeriod.minggu,
        totalKwh: 42.6,
        estimatedCostRp: 63900,
        savingPercent: 15,
        points: [
          EnergyBarPoint(label: 'Sen', kwh: 5.6, costRp: 8400),
          EnergyBarPoint(label: 'Sel', kwh: 6.1, costRp: 9150),
          EnergyBarPoint(label: 'Rab', kwh: 5.4, costRp: 8100),
          EnergyBarPoint(label: 'Kam', kwh: 7.2, costRp: 10800),
          EnergyBarPoint(label: 'Jum', kwh: 6.4, costRp: 9600),
          EnergyBarPoint(label: 'Sab', kwh: 6.8, costRp: 10200),
          EnergyBarPoint(label: 'Min', kwh: 5.1, costRp: 7650),
        ],
        roomBreakdowns: [
          RoomEnergyBreakdown(
            roomName: 'Ruang Tamu',
            kwh: 11.9,
            percentage: 0.28,
            activeDevices: 1,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar 1',
            kwh: 12.8,
            percentage: 0.30,
            activeDevices: 2,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar 2',
            kwh: 5.5,
            percentage: 0.13,
            activeDevices: 0,
          ),
          RoomEnergyBreakdown(
            roomName: 'Teras',
            kwh: 6.8,
            percentage: 0.16,
            activeDevices: 2,
          ),
          RoomEnergyBreakdown(
            roomName: 'Dapur',
            kwh: 3.8,
            percentage: 0.09,
            activeDevices: 1,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar Mandi',
            kwh: 1.8,
            percentage: 0.04,
            activeDevices: 0,
          ),
        ],
      ),
      StatsPeriod.bulan => const EnergyStats(
        period: StatsPeriod.bulan,
        totalKwh: 172.5,
        estimatedCostRp: 258750,
        savingPercent: 19,
        points: [
          EnergyBarPoint(label: 'M1', kwh: 44.8, costRp: 67200),
          EnergyBarPoint(label: 'M2', kwh: 41.9, costRp: 62850),
          EnergyBarPoint(label: 'M3', kwh: 46.2, costRp: 69300),
          EnergyBarPoint(label: 'M4', kwh: 39.6, costRp: 59400),
        ],
        roomBreakdowns: [
          RoomEnergyBreakdown(
            roomName: 'Ruang Tamu',
            kwh: 48.3,
            percentage: 0.28,
            activeDevices: 1,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar 1',
            kwh: 51.8,
            percentage: 0.30,
            activeDevices: 2,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar 2',
            kwh: 22.4,
            percentage: 0.13,
            activeDevices: 0,
          ),
          RoomEnergyBreakdown(
            roomName: 'Teras',
            kwh: 27.6,
            percentage: 0.16,
            activeDevices: 2,
          ),
          RoomEnergyBreakdown(
            roomName: 'Dapur',
            kwh: 15.5,
            percentage: 0.09,
            activeDevices: 1,
          ),
          RoomEnergyBreakdown(
            roomName: 'Kamar Mandi',
            kwh: 6.9,
            percentage: 0.04,
            activeDevices: 0,
          ),
        ],
      ),
    };
  }
}
