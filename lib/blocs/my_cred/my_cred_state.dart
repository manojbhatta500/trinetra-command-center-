part of 'my_cred_cubit.dart';

sealed class MyCredState {}

final class MyCredInitial extends MyCredState {}

final class MyCredLoading extends MyCredState {}


final class MyCredSuccess extends MyCredState {
  final MyCred data;
  MyCredSuccess(this.data);
}

final class MyCredFailed extends MyCredState {
  final String errorMsg;
  MyCredFailed(this.errorMsg);
}

