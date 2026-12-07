import '../../domain/entities/energy_stats.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../datasources/statistics_local_datasource.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  const StatisticsRepositoryImpl(this._localDataSource);

  final StatisticsLocalDataSource _localDataSource;

  @override
  Future<EnergyStats> getEnergyStats(StatsPeriod period) =>
      _localDataSource.getEnergyStats(period);
}
