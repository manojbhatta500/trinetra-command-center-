part of 'invite_cart_cubit.dart';

sealed class InviteCartState {}

final class InviteCartInitial extends InviteCartState {}

final class InviteCartLoading extends InviteCartState {}

final class InviteCartSuccess extends InviteCartState {
  final InviteCartModel data;
  InviteCartSuccess(this.data);
}

final class InviteCartError extends InviteCartState {
  final String message;
  InviteCartError(this.message);
}

/// The token is missing, invalid or expired (401): go to login.
final class InviteCartSessionExpired extends InviteCartState {}
