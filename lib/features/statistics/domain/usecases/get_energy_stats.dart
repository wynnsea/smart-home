import '../../../../core/usecase/usecase.dart';
import '../entities/energy_stats.dart';
import '../repositories/statistics_repository.dart';

class GetEnergyStats implements UseCase<EnergyStats, StatsPeriod> {
  const GetEnergyStats(this._repository);

  final StatisticsRepository _repository;

  @override
  Future<EnergyStats> call(StatsPeriod params) =>
      _repository.getEnergyStats(params);
}
