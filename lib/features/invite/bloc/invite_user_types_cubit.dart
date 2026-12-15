import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/invite/models/invite_models.dart';
import 'package:trinetra_command_center/features/invite/repository/invite_repository.dart';

part 'invite_user_types_state.dart';

/// Loads the user types the invitee can be given.
class InviteUserTypesCubit extends Cubit<InviteUserTypesState> {
  /// [repository] is only passed in tests; the app uses the default.
  InviteUserTypesCubit({InviteRepository? repository})
      : _repository = repository ?? InviteRepository(),
        super(InviteUserTypesInitial());

  final InviteRepository _repository;

  Future<void> fetchUserTypes() async {
    emit(InviteUserTypesLoading());
    final result = await _repository.fetchUserTypes();
    if (isClosed) return;
    result.fold(
      (error) => emit(InviteUserTypesError(error)),
      (data) => emit(InviteUserTypesSuccess(data)),
    );
  }
}
