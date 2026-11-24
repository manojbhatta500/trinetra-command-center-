part of 'auth_cubit.dart';

sealed class AuthState {}

final class AuthInitial extends AuthState {}


final class AuthLoading extends AuthState {}

final class AuthSuccess extends AuthState {
  final EmailLoginModel data;
  AuthSuccess(this.data);
}

final class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}