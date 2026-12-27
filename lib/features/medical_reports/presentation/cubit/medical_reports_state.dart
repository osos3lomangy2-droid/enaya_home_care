import 'package:equatable/equatable.dart';
import '../../domain/entities/medical_report_entity.dart';

abstract class MedicalReportsState extends Equatable {
  const MedicalReportsState();

  @override
  List<Object?> get props => [];
}

class MedicalReportsInitial extends MedicalReportsState {}

class MedicalReportsLoading extends MedicalReportsState {}

class MedicalReportsLoaded extends MedicalReportsState {
  final List<MedicalReportEntity> allReports;
  final List<MedicalReportEntity> filteredReports;
  final MedicalReportType? activeFilter;

  const MedicalReportsLoaded({
    required this.allReports,
    required this.filteredReports,
    this.activeFilter,
  });

  @override
  List<Object?> get props => [allReports, filteredReports, activeFilter];
}

class MedicalReportsError extends MedicalReportsState {
  final String message;

  const MedicalReportsError(this.message);

  @override
  List<Object?> get props => [message];
}
