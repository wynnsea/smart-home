part of 'home_bloc.dart';

enum HomeStatus { initial, loading, loaded, failure }

final class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.rooms = const [],
    this.selectedRoomIndex = 0,
    this.previousRoomIndex = 0,
    this.energyUsage,
    this.userProfile,
    this.errorMessage,
  });

  final HomeStatus status;
  final List<Room> rooms;
  final int selectedRoomIndex;
  final int previousRoomIndex;
  final EnergyUsage? energyUsage;
  final UserProfile? userProfile;
  final String? errorMessage;

  Room? get selectedRoom {
    if (rooms.isEmpty ||
        selectedRoomIndex < 0 ||
        selectedRoomIndex >= rooms.length) {
      return null;
    }
    return rooms[selectedRoomIndex];
  }

  HomeState copyWith({
    HomeStatus? status,
    List<Room>? rooms,
    int? selectedRoomIndex,
    int? previousRoomIndex,
    EnergyUsage? energyUsage,
    UserProfile? userProfile,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      rooms: rooms ?? this.rooms,
      selectedRoomIndex: selectedRoomIndex ?? this.selectedRoomIndex,
      previousRoomIndex: previousRoomIndex ?? this.previousRoomIndex,
      energyUsage: energyUsage ?? this.energyUsage,
      userProfile: userProfile ?? this.userProfile,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    rooms,
    selectedRoomIndex,
    previousRoomIndex,
    energyUsage,
    userProfile,
    errorMessage,
  ];
}
