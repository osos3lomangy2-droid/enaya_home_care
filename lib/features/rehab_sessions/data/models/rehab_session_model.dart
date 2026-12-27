import '../../domain/entities/rehab_session_entity.dart';

class RehabSessionModel extends RehabSessionEntity {
  const RehabSessionModel({
    required super.id,
    required super.name,
    required super.patientMrn,
    required super.therapyType,
    required super.sessionDate,
    required super.durationMinutes,
    required super.fimScore,
    required super.mobilityLevel,
    required super.painScore,
    required super.targetedGoals,
    required super.exercisesCompleted,
    required super.homeExerciseRecommendations,
    required super.therapistName,
    required super.nextSessionDate,
    required super.state,
  });

  factory RehabSessionModel.fromJson(Map<String, dynamic> json) {
    return RehabSessionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      therapyType: (json['therapy_type'] ?? 'physical_therapy').toString(),
      sessionDate: (json['session_date'] ?? '2026-11-29').toString(),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 45,
      fimScore: (json['fim_score'] as num?)?.toInt() ?? 78,
      mobilityLevel: (json['mobility_level'] ?? 'walker_assisted').toString(),
      painScore: (json['pain_score'] as num?)?.toInt() ?? 3,
      targetedGoals: (json['targeted_goals'] ?? '').toString(),
      exercisesCompleted: (json['exercises_completed'] ?? '').toString(),
      homeExerciseRecommendations:
          (json['home_exercise_recommendations'] ?? '').toString(),
      therapistName: (json['attending_therapist_name'] ??
              'أخصائي العلاج الطبيعي د. ياسر الغامدي')
          .toString(),
      nextSessionDate: (json['next_session_date'] ?? '2026-12-01').toString(),
      state: (json['state'] ?? 'completed').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_mrn': patientMrn,
      'therapy_type': therapyType,
      'session_date': sessionDate,
      'duration_minutes': durationMinutes,
      'fim_score': fimScore,
      'mobility_level': mobilityLevel,
      'pain_score': painScore,
      'targeted_goals': targetedGoals,
      'exercises_completed': exercisesCompleted,
      'home_exercise_recommendations': homeExerciseRecommendations,
      'attending_therapist_name': therapistName,
      'next_session_date': nextSessionDate,
      'state': state,
    };
  }
}

