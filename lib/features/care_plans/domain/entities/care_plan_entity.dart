import 'package:equatable/equatable.dart';

class CarePlanEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String doctorName;
  final String therapistName;
  final String primaryDiagnosis;
  final String rehabGoals;
  final String dailyExercises;
  final String nutritionInstructions;
  final String startDate;
  final String targetDate;
  final int progressPercentage;
  final String state;
  final String notes;

  const CarePlanEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.doctorName,
    required this.therapistName,
    required this.primaryDiagnosis,
    required this.rehabGoals,
    required this.dailyExercises,
    required this.nutritionInstructions,
    required this.startDate,
    required this.targetDate,
    required this.progressPercentage,
    required this.state,
    required this.notes,
  });

  List<String> get exerciseList => dailyExercises
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        doctorName,
        therapistName,
        primaryDiagnosis,
        rehabGoals,
        dailyExercises,
        nutritionInstructions,
        startDate,
        targetDate,
        progressPercentage,
        state,
        notes,
      ];
}

