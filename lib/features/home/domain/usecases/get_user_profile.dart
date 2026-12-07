import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/home_repository.dart';

class GetUserProfile implements UseCase<UserProfile, NoParams> {
  const GetUserProfile(this._repository);

  final HomeRepository _repository;

  @override
  Future<UserProfile> call(NoParams params) => _repository.getUserProfile();
}
