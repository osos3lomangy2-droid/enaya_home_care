import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/hospital_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, HospitalUserEntity>> loginOrRegister({
    required String phone,
    String? name,
    String? nationalId,
    String? gender,
    String? bloodGroup,
  }) async {
    try {
      final user = await remoteDataSource.loginOrRegister(
        phone: phone,
        name: name,
        nationalId: nationalId,
        gender: gender,
        bloodGroup: bloodGroup,
      );
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('حدث خطأ غير متوقع: $e'));
    }
  }
}
