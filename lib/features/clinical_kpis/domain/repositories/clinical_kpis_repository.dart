import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/clinical_kpi_entity.dart';

abstract class ClinicalKpisRepository {
  Future<Either<Failure, List<ClinicalKpiEntity>>> getClinicalKpis();

  Future<Either<Failure, ClinicalKpiEntity>> publishClinicalKpi({
    required String reportPeriod,
    required double bedOccupancyRate,
    required String notes,
  });
}

