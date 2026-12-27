import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/hospital_user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, HospitalUserEntity>> loginOrRegister({
    required String phone,
    String? name,
    String? nationalId,
    String? gender,
    String? bloodGroup,
  });
}
