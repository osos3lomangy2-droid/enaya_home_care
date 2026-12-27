import '../../domain/entities/clinical_kpi_entity.dart';

class ClinicalKpiModel extends ClinicalKpiEntity {
  const ClinicalKpiModel({
    required super.id,
    required super.name,
    required super.reportPeriod,
    required super.bedOccupancyRate,
    required super.avgBradenScore,
    required super.highFallRiskCount,
    required super.dischargeReadinessAvg,
    required super.avgTicketSlaHours,
    required super.activeHomeVisits,
    required super.preauthApprovalRate,
    required super.patientSatisfactionScore,
    required super.notes,
    required super.state,
  });

  factory ClinicalKpiModel.fromJson(Map<String, dynamic> json) {
    return ClinicalKpiModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      reportPeriod: json['report_period']?.toString() ??
          'الربع الرابع 2026 - العالمية للرعاية المنزلية',
      bedOccupancyRate:
          (json['bed_occupancy_rate'] as num?)?.toDouble() ?? 88.5,
      avgBradenScore: (json['avg_braden_score'] as num?)?.toDouble() ?? 14.2,
      highFallRiskCount:
          (json['high_fall_risk_count'] as num?)?.toInt() ?? 6,
      dischargeReadinessAvg:
          (json['discharge_readiness_avg'] as num?)?.toDouble() ?? 84.0,
      avgTicketSlaHours:
          (json['avg_ticket_sla_hours'] as num?)?.toDouble() ?? 2.4,
      activeHomeVisits: (json['active_home_visits'] as num?)?.toInt() ?? 24,
      preauthApprovalRate:
          (json['preauth_approval_rate'] as num?)?.toDouble() ?? 94.5,
      patientSatisfactionScore:
          (json['patient_satisfaction_score'] as num?)?.toDouble() ?? 4.8,
      notes: json['notes']?.toString() ?? '',
      state: json['state']?.toString() ?? 'published',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'report_period': reportPeriod,
      'bed_occupancy_rate': bedOccupancyRate,
      'avg_braden_score': avgBradenScore,
      'high_fall_risk_count': highFallRiskCount,
      'discharge_readiness_avg': dischargeReadinessAvg,
      'avg_ticket_sla_hours': avgTicketSlaHours,
      'active_home_visits': activeHomeVisits,
      'preauth_approval_rate': preauthApprovalRate,
      'patient_satisfaction_score': patientSatisfactionScore,
      'notes': notes,
      'state': state,
    };
  }
}
