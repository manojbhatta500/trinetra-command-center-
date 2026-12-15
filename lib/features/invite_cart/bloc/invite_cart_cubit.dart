import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/invite_cart/models/invite_cart_model.dart';
import 'package:trinetra_command_center/features/invite_cart/repository/invite_cart_repository.dart';

part 'invite_cart_state.dart';

class InviteCartCubit extends Cubit<InviteCartState> {
  /// [repository] is only passed in tests; the app uses the default.
  InviteCartCubit({InviteCartRepository? repository})
      : _repository = repository ?? InviteCartRepository(),
        super(InviteCartInitial());

  final InviteCartRepository _repository;

  Future<void> fetchInvites() async {
    emit(InviteCartLoading());
    await refreshInvites();
  }

  /// Reloads without the loading state, so the list stays on screen during
  /// pull to refresh.
  Future<void> refreshInvites() async {
    final result = await _repository.fetchInvites();
    if (isClosed) return; // page was closed while the request was running
    result.fold(
      (failure) => emit(
        failure.sessionExpired
            ? InviteCartSessionExpired()
            : InviteCartError(failure.message),
      ),
      (data) => emit(InviteCartSuccess(data)),
    );
  }
}
