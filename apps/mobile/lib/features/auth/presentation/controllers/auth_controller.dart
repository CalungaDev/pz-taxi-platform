import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../data/auth_api.dart';
import '../../data/auth_repository.dart';
import '../../data/models/user_model.dart';

enum AuthStatus { initial, loading, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
  });

  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  AuthState copyWith({AuthStatus? status, UserModel? user, String? errorMessage}) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

final secureTokenStorageProvider = Provider<SecureTokenStorage>((ref) => SecureTokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureTokenStorageProvider);
  return ApiClient(storage);
});

final authApiProvider = Provider<AuthApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return AuthApi(client);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    authApi: ref.watch(authApiProvider),
    tokenStorage: ref.watch(secureTokenStorageProvider),
  );
});

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState(status: AuthStatus.initial);

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> restoreSession() async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final user = await _repository.restoreSession().timeout(const Duration(seconds: 25));
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (error) {
      debugPrint('Auth restoreSession falhou: $error');
      await _repository.logout();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String identifier, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final response = await _repository.login(identifier: identifier, password: password);
      state = AuthState(status: AuthStatus.authenticated, user: response.user);
    } on ApiException catch (error) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: error.message);
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated, errorMessage: 'Nao foi possivel entrar. Verifica os dados e tenta novamente.');
    }
  }

  Future<void> register({required String name, required String phone, String? email, required String password, required String role}) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final response = await _repository.register(name: name, phone: phone, email: email, password: password, role: role);
      state = AuthState(status: AuthStatus.authenticated, user: response.user);
    } on ApiException catch (error) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: error.message);
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated, errorMessage: 'Nao foi possivel criar a conta. Tenta novamente.');
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
