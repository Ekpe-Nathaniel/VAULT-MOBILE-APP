import 'api_client.dart';
import '../storage/secure_storage_service.dart';
import '../../features/auth/providers/auth_provider.dart';

ApiClient createApiClient() {
  return ApiClient();
}

SecureStorageService createSecureStorage() {
  return SecureStorageService();
}

AuthProvider createAuthProvider({
  required ApiClient apiClient,
  required SecureStorageService storage,
}) {
  return AuthProvider(apiClient: apiClient, storage: storage);
}
