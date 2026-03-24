import 'package:delivery/core/Network/network.dart';
import 'package:delivery/core/Network/response_handler.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/model/tranactions_model.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/model/withdrawal_methods_model.dart';

class WalletRepo {
  final NetworkService _networkService = NetworkService.instance;

  // recharge wallet

  Future<ApiResponse<dynamic>> rechargeWallet({
    required String amount,
  }) async {
    try {
      final token = HiveHelper.getToken();
      final response =
          await _networkService.post(ApiEndpoints.rechargeBalance, data: {
        'amount': amount,
        'type': 'recharge'
      }, headers: {
        'Authorization': 'Bearer $token',
      });
      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      return ApiResponse(status: false, message: e.toString());
    }
  }

  // all transactions
  Future<ApiResponse<TransactionsResponse>> getTransactions(
      {int page = 1, int perPage = 20}) async {
    try {
      final token = HiveHelper.getToken();

      final response = await _networkService.get(
          '${ApiEndpoints.getTransactions}?page=$page&limit=$perPage&t=${DateTime.now().millisecondsSinceEpoch}',
          headers: {
            'Accept': 'application/json',
            'Cache-Control': 'no-cache, no-store, must-revalidate',
            'Pragma': 'no-cache',
            'Expires': '0',
            'lang': HiveHelper.getLanguage() ?? 'ar',
            'Authorization': 'Bearer $token',
          });

      if (response.status && response.data != null) {
        if (response.data is List) {
          // Handle case where response.data is a direct list
          final List<dynamic> transactionsList = response.data as List<dynamic>;
          final List<TransactionsModel> transactions = transactionsList
              .map((item) =>
                  TransactionsModel.fromJson(item as Map<String, dynamic>))
              .toList();

          final transactionsResponse = TransactionsResponse(
            data: transactions,
            paginate: null,
          );

          return ApiResponse.status(
            data: transactionsResponse,
            message: response.message!,
            statusCode: response.statusCode,
          );
        } else if (response.data is Map<String, dynamic>) {
          // Handle case where response.data is a map with data and paginate
          final Map<String, dynamic> responseData =
              response.data as Map<String, dynamic>;
          final List<dynamic> transactionsList =
              responseData['data'] as List<dynamic>? ?? [];
          final Map<String, dynamic>? paginateData =
              responseData['paginate'] as Map<String, dynamic>?;

          final List<TransactionsModel> transactions =
              transactionsList.map((item) {
            return TransactionsModel.fromJson(item as Map<String, dynamic>);
          }).toList();

          // Parse pagination
          PaginateModel? paginate;
          if (paginateData != null) {
            paginate = PaginateModel.fromJson(paginateData);
          }

          final transactionsResponse = TransactionsResponse(
            data: transactions,
            paginate: paginate,
          );

          return ApiResponse.status(
            data: transactionsResponse,
            message: response.message!,
            statusCode: response.statusCode,
          );
        } else {
          return ApiResponse.error(
            message: 'Invalid response format',
            statusCode: response.statusCode,
          );
        }
      } else {
        return ApiResponse.error(
          message: response.message!,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse(status: false, message: e.toString());
    }
  }

  // money withdrawal
  Future<ApiResponse<dynamic>> moneyWithdrawal({
    required String amount,
    required String withdrawalMethodId,
    String? phoneNumber,
    String? instaPayName,
  }) async {
    try {
      final token = HiveHelper.getToken();

      // Build data map based on provided parameters
      final Map<String, dynamic> data = {
        'amount': amount,
        'withdrawMethodId': withdrawalMethodId,
      };
      
      // Prioritize instaPayName for InstaPay methods, otherwise use phoneNumber
      if (instaPayName != null && instaPayName.isNotEmpty) {
        data['instaPayName'] = instaPayName;
      } else if (phoneNumber != null && phoneNumber.isNotEmpty) {
        data['phoneNumber'] = phoneNumber;
      }

      final response = await _networkService
          .post(ApiEndpoints.moneyWithdrawal, data: data, headers: {
        'Authorization': 'Bearer $token',
      });
      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      return ApiResponse(status: false, message: e.toString());
    }
  }

  // get withdrawal methods
  Future<ApiResponse<List<WithdrawalMethodModel>>>
      getWithdrawalMethods() async {
    try {
      final token = HiveHelper.getToken();
      final response = await _networkService
          .get(ApiEndpoints.getWithdrawalMethods, headers: {
        'Authorization': 'Bearer $token',
      });

      // Check if response is successful
      if (response.status && response.data != null) {
        // response.data is the array of withdrawal methods directly
        final methodsJson = response.data is List<dynamic>
            ? response.data as List<dynamic>
            : <dynamic>[];

        // Parse withdrawal methods list
        final methods = methodsJson
            .map((json) =>
                WithdrawalMethodModel.fromJson(json as Map<String, dynamic>))
            .toList();

        return ApiResponse(
          status: true,
          message: response.message ?? 'Success',
          data: methods,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse(
          status: false,
          message: response.message ?? 'Failed to load withdrawal methods',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse(
        status: false,
        message: 'حدث خطأ غير متوقع: ${e.toString()}',
      );
    }
  }


  Future<ApiResponse<dynamic>> getBalance() async {
    try {
      final token = HiveHelper.getToken();
      final response =
          await _networkService.get(
             '${ ApiEndpoints.getWalletBalance}?t=${DateTime.now().millisecondsSinceEpoch}'
              , headers: {
            'Accept': 'application/json',
            'Cache-Control': 'no-cache, no-store, must-revalidate',
            'Pragma': 'no-cache',
            'Expires': '0',
            'lang': HiveHelper.getLanguage() ?? 'ar',
            'Authorization': 'Bearer $token',
      });
      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      return ApiResponse(status: false, message: e.toString());
    }
  }
}
