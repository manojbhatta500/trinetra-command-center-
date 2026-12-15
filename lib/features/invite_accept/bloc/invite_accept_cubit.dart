import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/invite_accept/models/invite_accept_model.dart';
import 'package:trinetra_command_center/features/invite_accept/repository/invite_accept_repository.dart';

part 'invite_accept_state.dart';

/// Creates the account from an invite (`POST /invite/accept`).
class InviteAcceptCubit extends Cubit<InviteAcceptState> {
  InviteAcceptCubit() : super(InviteAcceptInitial());

  final InviteAcceptRepository _repository = InviteAcceptRepository();

  Future<void> acceptInvite({
    required String email,
    required String code,
    required String password,
  }) async {
    if (state is InviteAcceptLoading) return; // no double submit
    emit(InviteAcceptLoading());
    final result = await _repository.acceptInvite(
      email: email,
      code: code,
      password: password,
    );
    if (isClosed) return; // dialog was closed while the request was running
    result.fold(
      (error) => emit(InviteAcceptError(error)),
      (data) => emit(InviteAcceptSuccess(data)),
    );
  }
}
