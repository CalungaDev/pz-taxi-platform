import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_token_storage.dart';
import 'auth_api.dart';
import 'models/auth_response_model.dart';
import 'models/user_model.dart';

class AuthRepository {
  AuthRepository({required AuthApi authApi, required SecureTokenStorage tokenStorage})
      : _authApi = authApi,
        _tokenStorage = tokenStorage;

  final AuthApi _authApi;
  final SecureTokenStorage _tokenStorage;

  Future<AuthResponseModel> login({required String identifier, required String password}) async {
    final response = await _authApi.login(identifier: identifier, password: password);
    await _tokenStorage.saveAccessToken(response.accessToken);
    return response;
  }

  Future<AuthResponseModel> register({
    required String name,
    required String phone,
    String? email,
    required String password,
    required String role,
  }) async {
    final response = await _authApi.register(name: name, phone: phone, email: email, password: password, role: role);
    await _tokenStorage.saveAccessToken(response.accessToken);
    return response;
  }

  Future<UserModel> restoreSession() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw ApiException('Sessao nao encontrada.');
    }
    return _authApi.me();
  }

  Future<void> logout() async {
    await _tokenStorage.clearAccessToken();
  }
}
