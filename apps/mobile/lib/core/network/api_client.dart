import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../storage/secure_token_storage.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

final secureTokenStorageProvider = Provider<SecureTokenStorage>((ref) => SecureTokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureTokenStorageProvider);
  return ApiClient(storage);
});

class ApiClient {
  ApiClient(this._tokenStorage)
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    debugPrint('ApiClient iniciado com baseUrl: ${AppConfig.apiBaseUrl}');
    dio.interceptors.add(AuthInterceptor(_tokenStorage));
  }

  final SecureTokenStorage _tokenStorage;
  final Dio dio;

  ApiException mapError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
        return ApiException('Nao foi possivel conectar ao servidor.');
      }
      return ApiException.fromStatusCode(error.response?.statusCode);
    }
    return ApiException('Erro inesperado.');
  }
}
