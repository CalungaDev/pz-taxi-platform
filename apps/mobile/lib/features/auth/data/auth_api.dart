import '../../../core/network/api_client.dart';
import 'models/auth_response_model.dart';
import 'models/user_model.dart';

class AuthApi {
  AuthApi(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResponseModel> login({required String identifier, required String password}) async {
    try {
      final response = await _apiClient.dio.post('/auth/login', data: {
        'identifier': identifier,
        'password': password,
      });
      return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
    } catch (error) {
      throw _apiClient.mapError(error);
    }
  }

  Future<AuthResponseModel> register({
    required String name,
    required String phone,
    String? email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _apiClient.dio.post('/auth/register', data: {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'role': role,
      });
      return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
    } catch (error) {
      throw _apiClient.mapError(error);
    }
  }

  Future<UserModel> me() async {
    try {
      final response = await _apiClient.dio.get('/auth/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } catch (error) {
      throw _apiClient.mapError(error);
    }
  }
}
