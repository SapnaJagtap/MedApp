// lib/features/auth/data/repositories/auth_repository.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/auth_models.dart';

class AuthRepository {
  final ApiService _api;
  final FlutterSecureStorage _storage;

  AuthRepository({ApiService? api, FlutterSecureStorage? storage})
      : _api = api ?? apiService,
        _storage = storage ?? const FlutterSecureStorage();

  Future<AuthResponse> login(
      {required String username, required String password}) async {
    final response =
        await _api.login(LoginRequest(username: username, password: password));
    await _saveSession(response);
    return response;
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    final response = await _api.register(request);
    await _saveSession(response);
    return response;
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    ApiClient.reset();
  }

  Future<String?> getToken() => _storage.read(key: AppConstants.tokenKey);
  Future<String?> getRole() => _storage.read(key: AppConstants.userRoleKey);
  Future<String?> getUserId() => _storage.read(key: AppConstants.userIdKey);

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<UserProfile> getProfile() => _api.getMe();

  Future<void> _saveSession(AuthResponse response) async {
    await _storage.write(key: AppConstants.tokenKey, value: response.token);
    await _storage.write(key: AppConstants.userRoleKey, value: response.role);
    if (response.userId != null) {
      await _storage.write(
          key: AppConstants.userIdKey, value: response.userId.toString());
    }
  }
}
