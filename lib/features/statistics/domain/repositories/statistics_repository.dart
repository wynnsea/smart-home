import '../entities/energy_stats.dart';

abstract interface class StatisticsRepository {
  Future<EnergyStats> getEnergyStats(StatsPeriod period);
}
