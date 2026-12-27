import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/medical_consent_entity.dart';

abstract class MedicalConsentsRepository {
  Future<Either<Failure, List<MedicalConsentEntity>>> getConsents({
    int? patientId,
    String? mrn,
  });

  Future<Either<Failure, MedicalConsentEntity>> signConsent({
    required int consentId,
    required String guardianName,
    required String guardianNationalId,
    required String guardianRelation,
  });
}

