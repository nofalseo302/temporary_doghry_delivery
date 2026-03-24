import 'package:bloc/bloc.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/repo/wallet_repo.dart';
import 'package:meta/meta.dart';

part 'balance_state.dart';

class BalanceCubit extends Cubit<BalanceState> {
  WalletRepo walletRepo;
  dynamic balance;

  BalanceCubit(this.walletRepo) : super(BalanceInitial());
  set setBalance(value) {
    balance = value;
  }
  Future<void> getBalance() async {
    emit(GetBalanceLoading());
    try {
      final response = await walletRepo.getBalance();
      emit(
          GetBalanceSuccess(message: response.message!, data: response.data));
    } catch (e) {
      emit(GetBalanceFailure(errorMessage: e.toString()));
    }
  }
}
