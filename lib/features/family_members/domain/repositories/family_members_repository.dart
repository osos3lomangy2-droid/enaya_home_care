import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/family_member_entity.dart';

abstract class FamilyMembersRepository {
  Future<Either<Failure, List<FamilyMemberEntity>>> getFamilyMembers({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Either<Failure, FamilyMemberEntity>> addFamilyMember({
    required int patientId,
    required String name,
    required String relationship,
    required String nationalIdIqama,
    required String birthDate,
    required String gender,
    String bloodType = 'O+',
    String chronicConditions = '',
  });
}

