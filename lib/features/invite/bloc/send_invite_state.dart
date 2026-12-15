part of 'send_invite_cubit.dart';

sealed class SendInviteState {}

final class SendInviteInitial extends SendInviteState {}

final class SendInviteLoading extends SendInviteState {}

final class SendInviteSuccess extends SendInviteState {
  final CreateInviteResponse data;
  final String email;
  SendInviteSuccess(this.data, this.email);
}

final class SendInviteError extends SendInviteState {
  final String message;
  SendInviteError(this.message);
}
