import 'package:equatable/equatable.dart';

enum PatientPackageState { active, completed, expired, cancelled }

class PatientPackageEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final int packageId;
  final String packageName;
  final String category;
  final String categoryLabel;
  final int totalSessions;
  final int consumedSessions;
  final int remainingSessions;
  final String startDate;
  final String expiryDate;
  final PatientPackageState state;
  final String stateLabel;

  const PatientPackageEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.packageId,
    required this.packageName,
    required this.category,
    required this.categoryLabel,
    required this.totalSessions,
    required this.consumedSessions,
    required this.remainingSessions,
    required this.startDate,
    required this.expiryDate,
    required this.state,
    required this.stateLabel,
  });

  double get progressRatio {
    if (totalSessions <= 0) return 0.0;
    return (consumedSessions / totalSessions).clamp(0.0, 1.0);
  }

  PatientPackageEntity copyWith({
    int? consumedSessions,
    int? remainingSessions,
    PatientPackageState? state,
    String? stateLabel,
  }) {
    return PatientPackageEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      packageId: packageId,
      packageName: packageName,
      category: category,
      categoryLabel: categoryLabel,
      totalSessions: totalSessions,
      consumedSessions: consumedSessions ?? this.consumedSessions,
      remainingSessions: remainingSessions ?? this.remainingSessions,
      startDate: startDate,
      expiryDate: expiryDate,
      state: state ?? this.state,
      stateLabel: stateLabel ?? this.stateLabel,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        packageId,
        packageName,
        category,
        categoryLabel,
        totalSessions,
        consumedSessions,
        remainingSessions,
        startDate,
        expiryDate,
        state,
        stateLabel,
      ];
}

