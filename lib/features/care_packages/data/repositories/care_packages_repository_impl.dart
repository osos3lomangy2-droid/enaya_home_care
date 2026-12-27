import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/care_package_entity.dart';
import '../../domain/entities/patient_package_entity.dart';
import '../../domain/repositories/care_packages_repository.dart';
import '../datasources/care_packages_remote_data_source.dart';

class CarePackagesRepositoryImpl implements CarePackagesRepository {
  final CarePackagesRemoteDataSource remoteDataSource;

  CarePackagesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ({List<PatientPackageEntity> patientPackages, List<CarePackageEntity> catalog})>>
      getCarePackages({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    try {
      final res = await remoteDataSource.getCarePackages(
        patientId: patientId,
        phone: phone,
        mrn: mrn,
      );
      return Right((
        patientPackages: res.patientPackages,
        catalog: res.catalog,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> bookSession({
    required int patientPackageId,
    required String sessionDate,
    required String notes,
    required int currentConsumed,
    required int totalSessions,
  }) async {
    try {
      final res = await remoteDataSource.bookSession(
        patientPackageId: patientPackageId,
        sessionDate: sessionDate,
        notes: notes,
        currentConsumed: currentConsumed,
        totalSessions: totalSessions,
      );
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

