import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/features/all_users/repository/all_users_repository.dart';

part 'all_users_state.dart';

class AllUsersCubit extends Cubit<AllUsersState> {
  /// [repository] is only passed in tests; the app uses the default.
  AllUsersCubit({AllUsersRepository? repository})
      : _repository = repository ?? AllUsersRepository(),
        super(AllUsersInitial());

  final AllUsersRepository _repository;

  Future<void> fetchAllUsers() async {
    emit(AllUsersLoading());
    final result = await _repository.fetchAllUsers();
    if (isClosed) return; // dialog was closed while the request was running
    result.fold(
      (error) => emit(AllUsersError(error)),
      (data) => emit(AllUsersSuccess(data)),
    );
  }
}
