import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_or_register_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginOrRegisterUseCase loginOrRegisterUseCase;

  AuthCubit({required this.loginOrRegisterUseCase}) : super(AuthInitial());

  Future<void> loginOrRegister({
    required String phone,
    String? name,
    String? nationalId,
  }) async {
    emit(AuthLoading());

    final result = await loginOrRegisterUseCase(
      LoginOrRegisterParams(
        phone: phone,
        name: name,
        nationalId: nationalId,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }
}
