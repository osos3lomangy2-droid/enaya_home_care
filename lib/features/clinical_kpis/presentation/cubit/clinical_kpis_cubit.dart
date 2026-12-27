import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/clinical_kpi_entity.dart';
import '../../domain/repositories/clinical_kpis_repository.dart';
import 'clinical_kpis_state.dart';

class ClinicalKpisCubit extends Cubit<ClinicalKpisState> {
  final ClinicalKpisRepository repository;

  ClinicalKpisCubit({required this.repository})
      : super(const ClinicalKpisInitial());

  List<ClinicalKpiEntity> _currentKpis() {
    final s = state;
    if (s is ClinicalKpisLoaded) return s.kpis;
    if (s is ClinicalKpiPublishedSuccess) return s.kpis;
    return const [];
  }

  Future<void> loadClinicalKpis() async {
    emit(const ClinicalKpisLoading());
    final result = await repository.getClinicalKpis();
    result.fold(
      (failure) => emit(ClinicalKpisError(failure.message)),
      (kpis) => emit(ClinicalKpisLoaded(kpis: kpis)),
    );
  }

  Future<void> publishClinicalKpi({
    required String reportPeriod,
    required double bedOccupancyRate,
    required String notes,
  }) async {
    final current = _currentKpis();
    final result = await repository.publishClinicalKpi(
      reportPeriod: reportPeriod,
      bedOccupancyRate: bedOccupancyRate,
      notes: notes,
    );

    result.fold(
      (failure) => emit(ClinicalKpisError(failure.message)),
      (kpi) {
        final updated = [kpi, ...current];
        emit(ClinicalKpiPublishedSuccess(kpi: kpi, kpis: updated));
        emit(ClinicalKpisLoaded(kpis: updated));
      },
    );
  }
}

