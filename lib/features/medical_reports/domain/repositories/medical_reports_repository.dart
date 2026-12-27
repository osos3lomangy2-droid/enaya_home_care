import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/medical_report_entity.dart';

abstract class MedicalReportsRepository {
  Future<Either<Failure, List<MedicalReportEntity>>> getMedicalReports({
    int? patientId,
    String? phone,
    String? mrn,
    String? reportType,
  });
}
