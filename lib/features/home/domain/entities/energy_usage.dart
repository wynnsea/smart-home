import 'package:equatable/equatable.dart';

class EnergyUsage extends Equatable {
  const EnergyUsage({
    required this.date,
    required this.kwh,
    required this.comparisonText,
  });

  final DateTime date;
  final double kwh;
  final String comparisonText;

  @override
  List<Object?> get props => [date, kwh, comparisonText];
}
