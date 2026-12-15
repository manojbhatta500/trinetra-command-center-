part of 'invite_user_types_cubit.dart';

sealed class InviteUserTypesState {}

final class InviteUserTypesInitial extends InviteUserTypesState {}

final class InviteUserTypesLoading extends InviteUserTypesState {}

final class InviteUserTypesSuccess extends InviteUserTypesState {
  final InviteUserTypesModel data;
  InviteUserTypesSuccess(this.data);
}

final class InviteUserTypesError extends InviteUserTypesState {
  final String message;
  InviteUserTypesError(this.message);
}
