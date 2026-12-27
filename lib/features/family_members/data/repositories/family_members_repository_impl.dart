import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/family_member_entity.dart';
import '../../domain/repositories/family_members_repository.dart';
import '../datasources/family_members_remote_data_source.dart';

class FamilyMembersRepositoryImpl implements FamilyMembersRepository {
  final FamilyMembersRemoteDataSource remoteDataSource;

  FamilyMembersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<FamilyMemberEntity>>> getFamilyMembers({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    try {
      final list = await remoteDataSource.getFamilyMembers(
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
  Future<Either<Failure, FamilyMemberEntity>> addFamilyMember({
    required int patientId,
    required String name,
    required String relationship,
    required String nationalIdIqama,
    required String birthDate,
    required String gender,
    String bloodType = 'O+',
    String chronicConditions = '',
  }) async {
    try {
      final member = await remoteDataSource.addFamilyMember(
        patientId: patientId,
        name: name,
        relationship: relationship,
        nationalIdIqama: nationalIdIqama,
        birthDate: birthDate,
        gender: gender,
        bloodType: bloodType,
        chronicConditions: chronicConditions,
      );
      return Right(member);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

