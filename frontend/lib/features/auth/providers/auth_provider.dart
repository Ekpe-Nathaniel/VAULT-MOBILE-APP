import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final SecureStorageService _storage;

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _user;
  String? _error;

  AuthProvider({
    required ApiClient apiClient,
    required SecureStorageService storage,
  })  : _authService = AuthService(apiClient: apiClient, storage: storage),
        _storage = storage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> initialize() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final loggedIn = await _authService.tryAutoLogin();
      if (loggedIn) {
        _user = await _authService.getProfile();
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String username,
    required String password,
    String? fullName,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.signUp(
        email: email,
        username: username,
        password: password,
        fullName: fullName,
      );
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      _user = response.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> googleAuth({required String idToken, String? fullName}) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.googleAuth(
        idToken: idToken,
        fullName: fullName,
      );
      _user = response.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    notifyListeners();
  }

  Future<void> forgotPassword(String email) async {
    _error = null;
    notifyListeners();

    try {
      await _authService.forgotPassword(email);
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }

  Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    _error = null;
    notifyListeners();

    try {
      await _authService.resetPassword(token: token, newPassword: newPassword);
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyEmail(String token) async {
    _error = null;
    notifyListeners();

    try {
      await _authService.verifyEmail(token);
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _authService.getProfile();
      notifyListeners();
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? username,
    String? profilePicture,
  }) async {
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.updateProfile(
        fullName: fullName,
        username: username,
        profilePicture: profilePicture,
      );
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
