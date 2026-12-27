import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/medical_report_entity.dart';
import '../../domain/repositories/medical_reports_repository.dart';
import '../datasources/medical_reports_remote_data_source.dart';

class MedicalReportsRepositoryImpl implements MedicalReportsRepository {
  final MedicalReportsRemoteDataSource remoteDataSource;

  MedicalReportsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<MedicalReportEntity>>> getMedicalReports({
    int? patientId,
    String? phone,
    String? mrn,
    String? reportType,
  }) async {
    try {
      final reports = await remoteDataSource.getMedicalReports(
        patientId: patientId,
        phone: phone,
        mrn: mrn,
        reportType: reportType,
      );
      return Right(reports);
    } catch (e) {
      return Left(ServerFailure('تعذر جلب التقارير الطبية: $e'));
    }
  }
}
