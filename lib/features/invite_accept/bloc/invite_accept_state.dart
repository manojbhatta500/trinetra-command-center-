part of 'invite_accept_cubit.dart';

sealed class InviteAcceptState {}

final class InviteAcceptInitial extends InviteAcceptState {}

final class InviteAcceptLoading extends InviteAcceptState {}

final class InviteAcceptSuccess extends InviteAcceptState {
  final InviteAcceptModel data;
  InviteAcceptSuccess(this.data);
}

final class InviteAcceptError extends InviteAcceptState {
  final String message;
  InviteAcceptError(this.message);
}
