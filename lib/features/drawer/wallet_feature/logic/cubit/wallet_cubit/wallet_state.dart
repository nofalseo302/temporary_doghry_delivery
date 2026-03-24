part of 'wallet_cubit.dart';

@immutable
sealed class WalletState {}

final class WalletInitial extends WalletState {}

// recharge wallet states
final class RechargeWalletLoading extends WalletState {}
final class RechargeWalletSuccess extends WalletState {
  final String message;
  final dynamic data;
  RechargeWalletSuccess({required this.message, required this.data});
}
final class RechargeWalletFailure extends WalletState {
  final String errorMessage;
  final int? statusCode;
  RechargeWalletFailure({required this.errorMessage, this.statusCode});
}
// get transactions
final class GetTransactionsLoading extends WalletState {}
final class GetTransactionsLoadingMore extends WalletState {}
final class GetTransactionsSuccess extends WalletState {
  final String message;
  final List<TransactionsModel> transactions;
  final PaginateModel? paginate;
  final bool hasMorePages;
  final bool isLoadingMore;
  GetTransactionsSuccess({
    required this.message, 
    required this.transactions, 
    this.paginate,
    required this.hasMorePages,
    required this.isLoadingMore,
  });
}
final class GetTransactionsFailure extends WalletState {
  final String errorMessage;
  final int? statusCode;

  GetTransactionsFailure({required this.errorMessage, this.statusCode});
}
// get withdrawal methods
final class GetWithdrawalMethodsLoading extends WalletState {}
final class GetWithdrawalMethodsSuccess extends WalletState {
  final String message;
  final List<WithdrawalMethodModel> withdrawalMethods;
  GetWithdrawalMethodsSuccess({required this.message, required this.withdrawalMethods});
}
final class GetWithdrawalMethodsFailure extends WalletState {
  final String errorMessage;
  final int? statusCode;
  GetWithdrawalMethodsFailure({required this.errorMessage, this.statusCode});
}
// request withdrawal
final class RequestWithdrawalLoading extends WalletState {}
final class RequestWithdrawalSuccess extends WalletState {
  final String message;
  final dynamic data;
  RequestWithdrawalSuccess({required this.message, required this.data});
}
final class RequestWithdrawalFailure extends WalletState {
  final String errorMessage;
  final int? statusCode;
  RequestWithdrawalFailure({required this.errorMessage, this.statusCode});
}
