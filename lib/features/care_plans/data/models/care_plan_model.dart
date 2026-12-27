import '../../domain/entities/care_plan_entity.dart';

class CarePlanModel extends CarePlanEntity {
  const CarePlanModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.doctorName,
    required super.therapistName,
    required super.primaryDiagnosis,
    required super.rehabGoals,
    required super.dailyExercises,
    required super.nutritionInstructions,
    required super.startDate,
    required super.targetDate,
    required super.progressPercentage,
    required super.state,
    required super.notes,
  });

  factory CarePlanModel.fromJson(Map<String, dynamic> json) {
    return CarePlanModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? 'CP/2026/01301').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      doctorName: (json['doctor_name'] ?? 'د. فهد العتيبي').toString(),
      therapistName: (json['therapist_name'] ?? 'أ. سارة المنصور').toString(),
      primaryDiagnosis: (json['primary_diagnosis'] ?? '').toString(),
      rehabGoals: (json['rehab_goals'] ?? '').toString(),
      dailyExercises: (json['daily_exercises'] ?? '').toString(),
      nutritionInstructions: (json['nutrition_instructions'] ?? '').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      targetDate: (json['target_date'] ?? '').toString(),
      progressPercentage:
          (json['progress_percentage'] as num?)?.toInt() ?? 0,
      state: (json['state'] ?? 'active').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_id': patientId,
      'patient_name': patientName,
      'patient_mrn': patientMrn,
      'doctor_name': doctorName,
      'therapist_name': therapistName,
      'primary_diagnosis': primaryDiagnosis,
      'rehab_goals': rehabGoals,
      'daily_exercises': dailyExercises,
      'nutrition_instructions': nutritionInstructions,
      'start_date': startDate,
      'target_date': targetDate,
      'progress_percentage': progressPercentage,
      'state': state,
      'notes': notes,
    };
  }
}

