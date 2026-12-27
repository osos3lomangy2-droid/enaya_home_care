import '../../domain/entities/vaccination_entity.dart';

class VaccinationModel extends VaccinationEntity {
  const VaccinationModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.vaccineName,
    required super.targetDisease,
    required super.doseNumber,
    required super.dateAdministered,
    required super.nextDoseDate,
    required super.administeredBy,
    required super.batchNumber,
    required super.state,
    required super.stateLabel,
    required super.notes,
  });

  factory VaccinationModel.fromJson(Map<String, dynamic> json) {
    final rawState = (json['state'] ?? 'completed').toString().toLowerCase();
    final state = switch (rawState) {
      'scheduled' => VaccinationState.scheduled,
      'overdue' => VaccinationState.overdue,
      'cancelled' => VaccinationState.cancelled,
      _ => VaccinationState.completed,
    };

    final defaultStateLabel = switch (state) {
      VaccinationState.completed => 'مكتملة ومأخوذة',
      VaccinationState.scheduled => 'موعد مجدول',
      VaccinationState.overdue => 'مستحق ومتأخر',
      VaccinationState.cancelled => 'ملغي',
    };

    return VaccinationModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse('${json['patient_id']}') ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      vaccineName: (json['vaccine_name'] ?? '').toString(),
      targetDisease: (json['target_disease'] ?? '').toString(),
      doseNumber: json['dose_number'] is int
          ? json['dose_number'] as int
          : int.tryParse('${json['dose_number']}') ?? 1,
      dateAdministered: (json['date_administered'] ?? '').toString(),
      nextDoseDate: (json['next_dose_date'] ?? '').toString(),
      administeredBy: (json['administered_by'] ?? 'فريق التطعيم المنزلي - العالمية للرعاية المنزلية').toString(),
      batchNumber: (json['batch_number'] ?? '').toString(),
      state: state,
      stateLabel: (json['state_label'] ?? defaultStateLabel).toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }
}

