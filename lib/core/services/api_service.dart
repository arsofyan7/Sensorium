import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../utils/app_config.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.vpsUrl,
        connectTimeout: const Duration(milliseconds: 5000),
        receiveTimeout: const Duration(milliseconds: 3000),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );

    // Simple Interceptor for Logging in Debug Mode
    if (kDebugMode) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            debugPrint('⬆️ [DIO REQ] ${options.method} ${options.uri}');
            return handler.next(options);
          },
          onResponse: (response, handler) {
            debugPrint('⬇️ [DIO RES] [${response.statusCode}] ${response.requestOptions.path}');
            return handler.next(response);
          },
          onError: (DioException e, handler) {
            debugPrint('❌ [DIO ERR] ${e.message} | URL: ${e.requestOptions.path}');
            return handler.next(e);
          },
        ),
      );
    }
  }

  Dio get client => _dio;
}
