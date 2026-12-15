import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/invite_verify/models/invite_verify_model.dart';
import 'package:trinetra_command_center/features/invite_verify/repository/invite_verify_repository.dart';

part 'invite_verify_state.dart';

/// Checks an invite code (`POST /invite/verify`).
class InviteVerifyCubit extends Cubit<InviteVerifyState> {
  InviteVerifyCubit() : super(InviteVerifyInitial());

  final InviteVerifyRepository _repository = InviteVerifyRepository();

  Future<void> verifyInvite({
    required String email,
    required String code,
  }) async {
    if (state is InviteVerifyLoading) return; // no double submit
    emit(InviteVerifyLoading());
    final result = await _repository.verifyInvite(
      email: email,
      code: code,
    );
    if (isClosed) return; // dialog was closed while the request was running
    result.fold(
      (error) => emit(InviteVerifyError(error)),
      (data) => emit(InviteVerifySuccess(data, code)),
    );
  }
}
