import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/energy_stats.dart';
import '../../domain/usecases/get_energy_stats.dart';

part 'statistics_event.dart';
part 'statistics_state.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, StatisticsState> {
  StatisticsBloc({required this._getEnergyStats})
    : super(const StatisticsState()) {
    on<StatisticsStarted>(_onStarted);
    on<StatisticsPeriodChanged>(_onPeriodChanged);
    on<StatisticsBarSelected>(_onBarSelected);
  }

  final GetEnergyStats _getEnergyStats;

  Future<void> _onStarted(
    StatisticsStarted event,
    Emitter<StatisticsState> emit,
  ) async {
    await _loadPeriod(state.period, emit);
  }

  Future<void> _onPeriodChanged(
    StatisticsPeriodChanged event,
    Emitter<StatisticsState> emit,
  ) async {
    if (event.period == state.period && state.stats != null) return;
    emit(state.copyWith(period: event.period));
    await _loadPeriod(event.period, emit);
  }

  void _onBarSelected(
    StatisticsBarSelected event,
    Emitter<StatisticsState> emit,
  ) {
    emit(state.copyWith(selectedBarIndex: event.index));
  }

  Future<void> _loadPeriod(
    StatsPeriod period,
    Emitter<StatisticsState> emit,
  ) async {
    emit(state.copyWith(status: StatisticsStatus.loading));
    try {
      final stats = await _getEnergyStats(period);
      var maxIndex = 0;
      for (var i = 1; i < stats.points.length; i++) {
        if (stats.points[i].kwh > stats.points[maxIndex].kwh) {
          maxIndex = i;
        }
      }
      emit(
        state.copyWith(
          status: StatisticsStatus.loaded,
          period: period,
          stats: stats,
          selectedBarIndex: maxIndex,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: StatisticsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
