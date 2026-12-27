import 'package:equatable/equatable.dart';

class ClinicalKpiEntity extends Equatable {
  final int id;
  final String name;
  final String reportPeriod;
  final double bedOccupancyRate;
  final double avgBradenScore;
  final int highFallRiskCount;
  final double dischargeReadinessAvg;
  final double avgTicketSlaHours;
  final int activeHomeVisits;
  final double preauthApprovalRate;
  final double patientSatisfactionScore;
  final String notes;
  final String state;

  const ClinicalKpiEntity({
    required this.id,
    required this.name,
    required this.reportPeriod,
    required this.bedOccupancyRate,
    required this.avgBradenScore,
    required this.highFallRiskCount,
    required this.dischargeReadinessAvg,
    required this.avgTicketSlaHours,
    required this.activeHomeVisits,
    required this.preauthApprovalRate,
    required this.patientSatisfactionScore,
    required this.notes,
    required this.state,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        reportPeriod,
        bedOccupancyRate,
        avgBradenScore,
        highFallRiskCount,
        dischargeReadinessAvg,
        avgTicketSlaHours,
        activeHomeVisits,
        preauthApprovalRate,
        patientSatisfactionScore,
        notes,
        state,
      ];
}

