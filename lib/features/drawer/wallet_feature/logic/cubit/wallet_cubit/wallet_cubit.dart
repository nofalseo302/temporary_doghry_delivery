import 'package:bloc/bloc.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/model/tranactions_model.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/model/withdrawal_methods_model.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/repo/wallet_repo.dart';
import 'package:meta/meta.dart';

part 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final WalletRepo walletRepo;
  
  // Pagination state for transactions
  int _currentPage = 1;
  bool _hasMorePages = true;
  bool _isLoadingMore = false;
  List<TransactionsModel> _allTransactions = [];

  // Public getters for UI access
  List<TransactionsModel> get allTransactions => _allTransactions;
  bool get hasMorePages => _hasMorePages;

  WalletCubit(this.walletRepo) : super(WalletInitial());



  // recharge wallet
  Future<void> rechargeWallet({required String amount}) async {
    try {
      emit(RechargeWalletLoading());
      final result = await walletRepo.rechargeWallet(amount: amount);
      if (result.status || result.statusCode == 200) {
        emit(RechargeWalletSuccess(
            message: result.message!,
            data: result.data));
      } else {
        emit(RechargeWalletFailure(
            errorMessage: result.message!,
            statusCode: result.statusCode));
      }
    } catch (error) {
      emit(RechargeWalletFailure(
          errorMessage: 'حدث خطأ غير متوقع', statusCode: 500));
    }
  }

  // get transactions
  Future<void> getTransactions({int page = 1, int perPage = 20, bool refresh = false}) async {
    try {
      // Reset pagination state on refresh
      if (refresh) {
        _currentPage = 1;
        _hasMorePages = true;
        _allTransactions.clear();
        emit(GetTransactionsLoading());
      } else if (page > 1) {
        // Loading more data
        if (_isLoadingMore || !_hasMorePages) return;
        _isLoadingMore = true;
        emit(GetTransactionsLoadingMore());
      } else {
        emit(GetTransactionsLoading());
      }

      final result = await walletRepo.getTransactions(page: page, perPage: perPage);
      
      if ((result.status || result.statusCode == 200) && result.data != null) {
        final transactionsResponse = result.data!;
        
        if (page == 1) {
          // First page - replace all transactions
          _allTransactions = transactionsResponse.data;
        } else {
          // Subsequent pages - append to existing transactions
          _allTransactions.addAll(transactionsResponse.data);
        }
        
        // Update pagination state
        _currentPage = page;
        if (transactionsResponse.paginate != null) {
          _hasMorePages = transactionsResponse.paginate!.currentPage < transactionsResponse.paginate!.lastPage;
        } else {
          _hasMorePages = transactionsResponse.data.length >= perPage;
        }
        
        _isLoadingMore = false;
        
        emit(GetTransactionsSuccess(
          message: result.message!,
          transactions: _allTransactions,
          paginate: transactionsResponse.paginate,
          hasMorePages: _hasMorePages,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMore = false;
        emit(GetTransactionsFailure(
          errorMessage: result.message!,
          statusCode: result.statusCode));
      }
    } catch (error) {
      _isLoadingMore = false;
      emit(GetTransactionsFailure(
          errorMessage: 'حدث خطأ غير متوقع', statusCode: 500));
    }
  }

  // Load more transactions
  Future<void> loadMoreTransactions() async {
    if (!_isLoadingMore && _hasMorePages) {
      await getTransactions(page: _currentPage + 1, perPage: 20);
    }
  }

  // get withdrawal methods
  Future<void> getWithdrawalMethods() async {
    try {
      emit(GetWithdrawalMethodsLoading());
      final result = await walletRepo.getWithdrawalMethods();
      if (result.status && result.data != null) {
        emit(GetWithdrawalMethodsSuccess(
            message: result.message!,
            withdrawalMethods: result.data ?? []));
      } else {
        emit(GetWithdrawalMethodsFailure(
            errorMessage: result.message!,
            statusCode: result.statusCode));
      }
    } catch (error) {
      emit(GetWithdrawalMethodsFailure(
          errorMessage: 'حدث خطأ غير متوقع: ${error.toString()}', statusCode: 500));
    }
  }

  // request withdrawal
  Future<void> requestWithdrawal({
    required String amount,
    required String withdrawalMethodId,
     String? phoneNumber,
     String? instaPayName,

  }) async {
    try {
      emit(RequestWithdrawalLoading());
      final result = await walletRepo.moneyWithdrawal(
          amount: amount,
          withdrawalMethodId: withdrawalMethodId,
          instaPayName: instaPayName,
          phoneNumber: phoneNumber);
      if (result.status || result.statusCode == 200) {
        emit(RequestWithdrawalSuccess(
            message: result.message!,
            data: result.data));
      } else {
        emit(RequestWithdrawalFailure(
            errorMessage: result.message!,
            statusCode: result.statusCode));
      }
    } catch (error) {
      emit(RequestWithdrawalFailure(
          errorMessage: 'حدث خطأ غير متوقع', statusCode: 500));
    }
  }


}
