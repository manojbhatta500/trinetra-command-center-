import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/invite/models/invite_models.dart';
import 'package:trinetra_command_center/features/invite/repository/invite_repository.dart';

part 'send_invite_state.dart';

/// Sends one invite (`POST /invite/`).
class SendInviteCubit extends Cubit<SendInviteState> {
  /// [repository] is only passed in tests; the app uses the default.
  SendInviteCubit({InviteRepository? repository})
      : _repository = repository ?? InviteRepository(),
        super(SendInviteInitial());

  final InviteRepository _repository;

  Future<void> sendInvite({
    required String email,
    required int userTypeId,
  }) async {
    if (state is SendInviteLoading) return; // no double submit
    emit(SendInviteLoading());
    final result = await _repository.createInvite(
      CreateInvitePayload(email: email, userTypeId: userTypeId),
    );
    if (isClosed) return;
    result.fold(
      (error) => emit(SendInviteError(error)),
      (data) => emit(SendInviteSuccess(data, email)),
    );
  }

  /// Back to the empty form ("Invite another").
  void reset() => emit(SendInviteInitial());
}
