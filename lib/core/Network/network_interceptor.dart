import 'package:dio/dio.dart';
import 'Network_connection/cubit/network_cubit.dart';

class NetworkInterceptor extends Interceptor {
  final NetworkCubit networkCubit;

  NetworkInterceptor(this.networkCubit);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!networkCubit.isConnected) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: 'لا يوجد اتصال بالإنترنت',
          message: 'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك بالشبكة والمحاولة مرة أخرى.',
        ),
      );
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {

      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          error: 'لا يوجد اتصال بالإنترنت',
          message: 'فشل الاتصال بالخادم. يرجى التحقق من اتصالك بالإنترنت.',
        ),
      );
    }

    return handler.next(err);
  }
}

