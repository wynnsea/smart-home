part of 'statistics_bloc.dart';

sealed class StatisticsEvent extends Equatable {
  const StatisticsEvent();

  @override
  List<Object?> get props => const [];
}

final class StatisticsStarted extends StatisticsEvent {
  const StatisticsStarted();
}

final class StatisticsPeriodChanged extends StatisticsEvent {
  const StatisticsPeriodChanged(this.period);

  final StatsPeriod period;

  @override
  List<Object?> get props => [period];
}

final class StatisticsBarSelected extends StatisticsEvent {
  const StatisticsBarSelected(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}
