part of 'all_users_cubit.dart';

sealed class AllUsersState {}

final class AllUsersInitial extends AllUsersState {}

final class AllUsersLoading extends AllUsersState {}

final class AllUsersSuccess extends AllUsersState {
  final AllUsersModel data;
  AllUsersSuccess(this.data);
}

final class AllUsersError extends AllUsersState {
  final String message;
  AllUsersError(this.message);
}
