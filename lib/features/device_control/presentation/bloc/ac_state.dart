part of 'ac_bloc.dart';

enum AcStatus { initial, loading, loaded, failure }

final class AcState extends Equatable {
  const AcState({
    this.status = AcStatus.initial,
    this.isOn = true,
    this.suhu = 3,
    this.previousSuhu = 3,
    this.mode = AcMode.otomatis,
    this.relatedDevices = const [],
    this.errorMessage,
  });

  final AcStatus status;
  final bool isOn;
  final int suhu;
  final int previousSuhu;
  final AcMode mode;
  final List<RelatedDevice> relatedDevices;
  final String? errorMessage;

  AcState copyWith({
    AcStatus? status,
    bool? isOn,
    int? suhu,
    int? previousSuhu,
    AcMode? mode,
    List<RelatedDevice>? relatedDevices,
    String? errorMessage,
  }) {
    return AcState(
      status: status ?? this.status,
      isOn: isOn ?? this.isOn,
      suhu: suhu ?? this.suhu,
      previousSuhu: previousSuhu ?? this.previousSuhu,
      mode: mode ?? this.mode,
      relatedDevices: relatedDevices ?? this.relatedDevices,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isOn,
    suhu,
    previousSuhu,
    mode,
    relatedDevices,
    errorMessage,
  ];
}
