part of 'statistics_bloc.dart';

enum StatisticsStatus { initial, loading, loaded, failure }

final class StatisticsState extends Equatable {
  const StatisticsState({
    this.status = StatisticsStatus.initial,
    this.period = StatsPeriod.minggu,
    this.stats,
    this.selectedBarIndex = 3,
    this.errorMessage,
  });

  final StatisticsStatus status;
  final StatsPeriod period;
  final EnergyStats? stats;
  final int selectedBarIndex;
  final String? errorMessage;

  EnergyBarPoint? get selectedPoint {
    final points = stats?.points;
    if (points == null || points.isEmpty) return null;
    final idx = selectedBarIndex.clamp(0, points.length - 1);
    return points[idx];
  }

  StatisticsState copyWith({
    StatisticsStatus? status,
    StatsPeriod? period,
    EnergyStats? stats,
    int? selectedBarIndex,
    String? errorMessage,
  }) {
    return StatisticsState(
      status: status ?? this.status,
      period: period ?? this.period,
      stats: stats ?? this.stats,
      selectedBarIndex: selectedBarIndex ?? this.selectedBarIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    period,
    stats,
    selectedBarIndex,
    errorMessage,
  ];
}
