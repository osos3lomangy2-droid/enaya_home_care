import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/hospital_user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginOrRegisterParams {
  final String phone;
  final String? name;
  final String? nationalId;

  LoginOrRegisterParams({
    required this.phone,
    this.name,
    this.nationalId,
  });
}

class LoginOrRegisterUseCase {
  final AuthRepository repository;

  LoginOrRegisterUseCase(this.repository);

  Future<Either<Failure, HospitalUserEntity>> call(LoginOrRegisterParams params) {
    if (params.phone.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('يرجى إدخال رقم الهاتف')),
      );
    }
    return repository.loginOrRegister(
      phone: params.phone.trim(),
      name: params.name?.trim(),
      nationalId: params.nationalId?.trim(),
    );
  }
}
