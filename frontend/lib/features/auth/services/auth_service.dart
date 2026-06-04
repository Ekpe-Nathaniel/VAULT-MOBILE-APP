import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  AuthService({required this._apiClient, required SecureStorageService storage})
    : _storage = storage;

  Future<AuthResponse> signUp({
    required String email,
    required String username,
    required String password,
    String? fullName,
  }) async {
    try {
      final response = await _apiClient.post(
        '/auth/signup',
        data: {
          'email': email,
          'username': username,
          'password': password,
          'full_name': fullName,
        },
      );
      return AuthResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _apiClient.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final authResponse = AuthResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      await _saveTokens(authResponse, rememberMe);
      return authResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> googleAuth({
    required String idToken,
    String? fullName,
  }) async {
    try {
      final response = await _apiClient.post(
        '/auth/google',
        data: {'id_token': idToken, 'full_name': fullName},
      );
      final authResponse = AuthResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      await _saveTokens(authResponse, true);
      return authResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        await _apiClient.post(
          '/auth/logout',
          data: {'refresh_token': refreshToken},
        );
      }
    } catch (_) {
      // ignore logout errors - still clear local state
    }
    await _storage.clearAll();
    _apiClient.setAccessToken(null);
  }

  Future<TokenResponse> refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) {
        throw AuthException('No refresh token available');
      }
      final response = await _apiClient.post(
        '/auth/refresh-token',
        data: {'refresh_token': refreshToken},
      );
      final tokenResponse = TokenResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      await _storage.saveAccessToken(tokenResponse.accessToken);
      await _storage.saveRefreshToken(tokenResponse.refreshToken);
      _apiClient.setAccessToken(tokenResponse.accessToken);
      return tokenResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _apiClient.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post(
        '/auth/reset-password',
        data: {'token': token, 'new_password': newPassword},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> verifyEmail(String token) async {
    try {
      await _apiClient.post('/auth/verify-email', data: {'token': token});
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final response = await _apiClient.get('/user/profile');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> updateProfile({
    String? fullName,
    String? username,
    String? profilePicture,
  }) async {
    try {
      final response = await _apiClient.put(
        '/user/profile',
        data: {
          'full_name': fullName,
          'username': username,
          'profile_picture': profilePicture,
        },
      );
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<bool> tryAutoLogin() async {
    try {
      final rememberMe = await _storage.getRememberMe();
      if (!rememberMe) return false;

      final accessToken = await _storage.getAccessToken();
      if (accessToken != null) {
        _apiClient.setAccessToken(accessToken);
        return true;
      }

      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        await refreshToken();
        return true;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _saveTokens(AuthResponse authResponse, bool rememberMe) async {
    await _storage.saveAccessToken(authResponse.accessToken);
    await _storage.saveRefreshToken(authResponse.refreshToken);
    await _storage.saveUserData(authResponse.user.toJson());
    await _storage.setRememberMe(rememberMe);
    _apiClient.setAccessToken(authResponse.accessToken);
  }

  AuthException _handleError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode ?? 500;
      final detail = _extractDetail(e.response!.data);
      return AuthException(detail, statusCode: statusCode);
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return AuthException(
        'Connection timed out. Please check your internet connection.',
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return AuthException('Unable to connect to server. Please try again.');
    }
    return AuthException('An unexpected error occurred. Please try again.');
  }

  String _extractDetail(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is String) return detail;
        if (detail is List && detail.isNotEmpty) {
          final first = detail[0];
          if (first is Map && first.containsKey('msg')) {
            return first['msg'] as String;
          }
        }
      }
      if (data.containsKey('message')) {
        return data['message'] as String;
      }
    }
    return 'An error occurred. Please try again.';
  }
}

class AuthException implements Exception {
  final String message;
  final int? statusCode;

  AuthException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
