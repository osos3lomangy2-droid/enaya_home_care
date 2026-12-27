import '../../domain/entities/prescription_entity.dart';
import 'medication_item_model.dart';

class PrescriptionModel extends PrescriptionEntity {
  const PrescriptionModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.doctorName,
    required super.date,
    required super.diagnosis,
    required super.state,
    required super.stateLabel,
    required super.notes,
    required super.lines,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    final rawState = (json['state'] ?? 'active').toString().toLowerCase();
    final state = switch (rawState) {
      'draft' => PrescriptionStatus.draft,
      'dispensed' => PrescriptionStatus.dispensed,
      'completed' => PrescriptionStatus.completed,
      'cancelled' => PrescriptionStatus.cancelled,
      _ => PrescriptionStatus.active,
    };

    final defaultStateLabel = switch (state) {
      PrescriptionStatus.draft => 'مسودة',
      PrescriptionStatus.active => 'سارية',
      PrescriptionStatus.dispensed => 'مصروفة',
      PrescriptionStatus.completed => 'مكتملة',
      PrescriptionStatus.cancelled => 'ملغاة',
    };

    final rawLines = json['lines'] is List ? json['lines'] as List : const [];
    final lines = rawLines
        .whereType<Map<String, dynamic>>()
        .map(MedicationItemModel.fromJson)
        .toList();

    return PrescriptionModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse('${json['patient_id']}') ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      doctorName: (json['doctor_name'] ?? 'د. خالد عبد الرحمن').toString(),
      date: (json['date'] ?? '2026-11-25').toString(),
      diagnosis: (json['diagnosis'] ?? '').toString(),
      state: state,
      stateLabel: (json['state_label'] ?? defaultStateLabel).toString(),
      notes: (json['notes'] ?? '').toString(),
      lines: lines,
    );
  }
}

