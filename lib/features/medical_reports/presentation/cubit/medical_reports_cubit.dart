import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/medical_report_entity.dart';
import '../../domain/repositories/medical_reports_repository.dart';
import 'medical_reports_state.dart';

class MedicalReportsCubit extends Cubit<MedicalReportsState> {
  final MedicalReportsRepository repository;

  MedicalReportsCubit({required this.repository}) : super(MedicalReportsInitial());

  List<MedicalReportEntity> _allReports = [];
  MedicalReportType? _activeFilter;

  Future<void> fetchReports({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(MedicalReportsLoading());

    final result = await repository.getMedicalReports(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );

    result.fold(
      (failure) => emit(MedicalReportsError(failure.message)),
      (reports) {
        _allReports = reports;
        _applyFilter(_activeFilter);
      },
    );
  }

  void setFilter(MedicalReportType? filter) {
    _activeFilter = filter;
    _applyFilter(filter);
  }

  void _applyFilter(MedicalReportType? filter) {
    if (filter == null) {
      emit(MedicalReportsLoaded(
        allReports: _allReports,
        filteredReports: _allReports,
        activeFilter: null,
      ));
    } else {
      final filtered = _allReports.where((r) => r.reportType == filter).toList();
      emit(MedicalReportsLoaded(
        allReports: _allReports,
        filteredReports: filtered,
        activeFilter: filter,
      ));
    }
  }
}
