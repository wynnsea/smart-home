import '../../../../core/network/api_client.dart';
import '../../domain/entities/energy_stats.dart';
import 'statistics_local_datasource.dart';

class StatisticsRemoteDataSource implements StatisticsLocalDataSource {
  const StatisticsRemoteDataSource({
    required ApiClient apiClient,
    required StatisticsLocalDataSource fallback,
  }) : _apiClient = apiClient,
       _fallback = fallback;

  final ApiClient _apiClient;
  final StatisticsLocalDataSource _fallback;

  @override
  Future<EnergyStats> getEnergyStats(StatsPeriod period) async {
    try {
      final data = await _apiClient.getJson(
        '/api/statistics?period=${period.name}',
      );
      final rawPoints = data['points'] as List<dynamic>;
      final rawBreakdowns = data['roomBreakdowns'] as List<dynamic>;

      return EnergyStats(
        period: period,
        totalKwh: (data['totalKwh'] as num).toDouble(),
        estimatedCostRp: (data['estimatedCostRp'] as num).toInt(),
        savingPercent: (data['savingPercent'] as num).toInt(),
        points: rawPoints.map((item) {
          final p = item as Map<String, dynamic>;
          return EnergyBarPoint(
            label: p['label'] as String,
            kwh: (p['kwh'] as num).toDouble(),
            costRp: (p['costRp'] as num).toInt(),
          );
        }).toList(),
        roomBreakdowns: rawBreakdowns.map((item) {
          final r = item as Map<String, dynamic>;
          return RoomEnergyBreakdown(
            roomName: r['roomName'] as String,
            kwh: (r['kwh'] as num).toDouble(),
            percentage: (r['percentage'] as num).toDouble(),
            activeDevices: (r['activeDevices'] as num).toInt(),
          );
        }).toList(),
      );
    } catch (_) {
      return _fallback.getEnergyStats(period);
    }
  }
}
