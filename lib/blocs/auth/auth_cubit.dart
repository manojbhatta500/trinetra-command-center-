import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/models/auth/auth_models.dart';
import 'package:trinetra_command_center/repository/auth/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  AuthRepository manager = AuthRepository();

  Future<void> emailLogin(String email, String password) async {
    emit(AuthLoading());
    final result = await manager.emailLogin(email, password);

    result.fold(
      (error) => emit(AuthError(error)),
      (data) => emit(AuthSuccess(data)),
    );
  }

}
