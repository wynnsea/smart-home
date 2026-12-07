import '../../../../core/usecase/usecase.dart';
import '../entities/room.dart';
import '../repositories/home_repository.dart';

class GetRooms implements UseCase<List<Room>, NoParams> {
  const GetRooms(this._repository);

  final HomeRepository _repository;

  @override
  Future<List<Room>> call(NoParams params) => _repository.getRooms();
}
