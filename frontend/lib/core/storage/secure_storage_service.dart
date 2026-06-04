import 'dart:convert';

const String _accessTokenKey = 'access_token';
const String _refreshTokenKey = 'refresh_token';
const String _userDataKey = 'user_data';
const String _rememberMeKey = 'remember_me';

class SecureStorageService {
  static final Map<String, String> _inMemoryStore = {};

  Future<void> saveAccessToken(String token) async {
    _inMemoryStore[_accessTokenKey] = token;
  }

  Future<String?> getAccessToken() async {
    return _inMemoryStore[_accessTokenKey];
  }

  Future<void> saveRefreshToken(String token) async {
    _inMemoryStore[_refreshTokenKey] = token;
  }

  Future<String?> getRefreshToken() async {
    return _inMemoryStore[_refreshTokenKey];
  }

  Future<void> saveUserData(Map<String, dynamic> userData) async {
    _inMemoryStore[_userDataKey] = jsonEncode(userData);
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final data = _inMemoryStore[_userDataKey];
    if (data != null) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> setRememberMe(bool value) async {
    _inMemoryStore[_rememberMeKey] = value.toString();
  }

  Future<bool> getRememberMe() async {
    final value = _inMemoryStore[_rememberMeKey];
    return value == 'true';
  }

  Future<void> clearAll() async {
    _inMemoryStore.clear();
  }

  Future<void> clearTokens() async {
    _inMemoryStore.remove(_accessTokenKey);
    _inMemoryStore.remove(_refreshTokenKey);
    _inMemoryStore.remove(_userDataKey);
  }
}
