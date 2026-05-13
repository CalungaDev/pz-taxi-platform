import 'package:dio/dio.dart';
import '../config/app_config.dart';

class ApiClient {
  ApiClient() : dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl, connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 20)));

  final Dio dio;

  void setToken(String? token) {
    dio.options.headers['Authorization'] = token == null ? null : 'Bearer $token';
  }
}
