import 'package:equatable/equatable.dart';

class RehabSessionEntity extends Equatable {
  final int id;
  final String name;
  final String patientMrn;
  final String therapyType;
  final String sessionDate;
  final int durationMinutes;
  final int fimScore;
  final String mobilityLevel;
  final int painScore;
  final String targetedGoals;
  final String exercisesCompleted;
  final String homeExerciseRecommendations;
  final String therapistName;
  final String nextSessionDate;
  final String state;

  const RehabSessionEntity({
    required this.id,
    required this.name,
    required this.patientMrn,
    required this.therapyType,
    required this.sessionDate,
    required this.durationMinutes,
    required this.fimScore,
    required this.mobilityLevel,
    required this.painScore,
    required this.targetedGoals,
    required this.exercisesCompleted,
    required this.homeExerciseRecommendations,
    required this.therapistName,
    required this.nextSessionDate,
    required this.state,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        patientMrn,
        therapyType,
        sessionDate,
        durationMinutes,
        fimScore,
        mobilityLevel,
        painScore,
        targetedGoals,
        exercisesCompleted,
        homeExerciseRecommendations,
        therapistName,
        nextSessionDate,
        state,
      ];
}

