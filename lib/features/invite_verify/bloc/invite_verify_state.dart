part of 'invite_verify_cubit.dart';

sealed class InviteVerifyState {}

final class InviteVerifyInitial extends InviteVerifyState {}

final class InviteVerifyLoading extends InviteVerifyState {}

final class InviteVerifySuccess extends InviteVerifyState {
  final InviteVerifyModel data;

  /// The code that was checked. Accept needs the same one.
  final String code;
  InviteVerifySuccess(this.data, this.code);
}

final class InviteVerifyError extends InviteVerifyState {
  final String message;
  InviteVerifyError(this.message);
}
