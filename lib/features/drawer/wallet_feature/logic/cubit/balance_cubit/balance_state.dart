part of 'balance_cubit.dart';

@immutable
sealed class BalanceState {}

final class BalanceInitial extends BalanceState {}
final class GetBalanceLoading extends BalanceState {}
final class GetBalanceSuccess extends BalanceState {
  final String message;
  final dynamic data;
  GetBalanceSuccess({required this.message, required this.data});
}
final class GetBalanceFailure extends BalanceState {
  final String errorMessage;
  GetBalanceFailure({required this.errorMessage});
}
