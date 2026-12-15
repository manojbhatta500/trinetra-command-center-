import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/models/auth/my_cred.dart';
import 'package:trinetra_command_center/repository/auth/auth_repository.dart';

part 'my_cred_state.dart';

class MyCredCubit extends Cubit<MyCredState> {
  MyCredCubit() : super(MyCredInitial());

  AuthRepository manager = AuthRepository();

  Future<void> get_my_cred(String token) async {
    
    emit(MyCredLoading());
    final result = await manager.getMyCred(token);
    result.fold(
      (error) => emit(MyCredFailed(error)),
      (data) => emit(MyCredSuccess(data)),
    );
  }
}
