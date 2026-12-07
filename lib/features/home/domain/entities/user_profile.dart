import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({required this.name, required this.initials});

  final String name;
  final String initials;

  @override
  List<Object?> get props => [name, initials];
}
