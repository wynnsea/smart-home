import 'package:equatable/equatable.dart';

abstract interface class UseCase<T, Params> {
  Future<T> call(Params params);
}

final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
