import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/clinical_kpi_entity.dart';
import '../../domain/repositories/clinical_kpis_repository.dart';
import '../datasources/clinical_kpis_remote_data_source.dart';

class ClinicalKpisRepositoryImpl implements ClinicalKpisRepository {
  final ClinicalKpisRemoteDataSource remoteDataSource;

  ClinicalKpisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ClinicalKpiEntity>>> getClinicalKpis() async {
    try {
      final result = await remoteDataSource.getClinicalKpis();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ClinicalKpiEntity>> publishClinicalKpi({
    required String reportPeriod,
    required double bedOccupancyRate,
    required String notes,
  }) async {
    try {
      final result = await remoteDataSource.publishClinicalKpi(
        reportPeriod: reportPeriod,
        bedOccupancyRate: bedOccupancyRate,
        notes: notes,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

