import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(apiClientProvider));
});

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthRepository(this._apiClient);

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final authResponse = AuthResponse.fromJson(response.data['data']);
    await _saveTokens(authResponse);
    return authResponse;
  }

  Future<AuthResponse> registerCustomer({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    int? cityId,
    int? districtId,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.registerCustomer,
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'phone': phone,
        'city_id': cityId,
        'district_id': districtId,
      },
    );
    final authResponse = AuthResponse.fromJson(response.data['data']);
    await _saveTokens(authResponse);
    return authResponse;
  }

  Future<AuthResponse> registerBusiness({
    required String businessName,
    required String fullName,
    required String email,
    required String password,
    String? phone,
    int? categoryId,
    int? cityId,
    int? districtId,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.registerBusiness,
      data: {
        'business_name': businessName,
        'full_name': fullName,
        'email': email,
        'password': password,
        'phone': phone,
        'category_id': categoryId,
        'city_id': cityId,
        'district_id': districtId,
      },
    );
    final authResponse = AuthResponse.fromJson(response.data['data']);
    await _saveTokens(authResponse);
    return authResponse;
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConstants.logout);
    } catch (_) {}
    await _storage.deleteAll();
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final token = await _storage.read(key: 'access_token');
      if (token == null) return null;
      final response = await _apiClient.get('/auth/me');
      return UserModel.fromJson(response.data['data']);
    } catch (_) {
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: 'access_token');
    return token != null;
  }

  Future<void> _saveTokens(AuthResponse authResponse) async {
    await _storage.write(key: 'access_token', value: authResponse.accessToken);
    await _storage.write(key: 'refresh_token', value: authResponse.refreshToken);
  }
}
