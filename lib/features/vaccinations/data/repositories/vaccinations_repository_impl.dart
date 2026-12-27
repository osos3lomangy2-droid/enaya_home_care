import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/vaccination_entity.dart';
import '../../domain/repositories/vaccinations_repository.dart';
import '../datasources/vaccinations_remote_data_source.dart';

class VaccinationsRepositoryImpl implements VaccinationsRepository {
  final VaccinationsRemoteDataSource remoteDataSource;

  VaccinationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<VaccinationEntity>>> getVaccinations({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    try {
      final list = await remoteDataSource.getVaccinations(
        patientId: patientId,
        phone: phone,
        mrn: mrn,
      );
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> scheduleVaccination({
    required int patientId,
    required String vaccineName,
    required String preferredDate,
    required String serviceLocation,
  }) async {
    try {
      final res = await remoteDataSource.scheduleVaccination(
        patientId: patientId,
        vaccineName: vaccineName,
        preferredDate: preferredDate,
        serviceLocation: serviceLocation,
      );
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

