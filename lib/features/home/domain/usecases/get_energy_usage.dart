import '../../../../core/usecase/usecase.dart';
import '../entities/energy_usage.dart';
import '../repositories/home_repository.dart';

class GetEnergyUsage implements UseCase<EnergyUsage, NoParams> {
  const GetEnergyUsage(this._repository);

  final HomeRepository _repository;

  @override
  Future<EnergyUsage> call(NoParams params) => _repository.getEnergyUsage();
}
