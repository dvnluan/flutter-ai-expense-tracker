import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../error/exceptions.dart';

class AuthService {
  final ApiClient apiClient;
  final FlutterSecureStorage secureStorage;
  final SharedPreferences sharedPreferences;

  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';

  AuthService({
    required this.apiClient,
    required this.secureStorage,
    required this.sharedPreferences,
  });

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getToken() async {
    return await secureStorage.read(key: _tokenKey);
  }

  String? getUserName() {
    return sharedPreferences.getString(_userNameKey);
  }

  Future<void> login(String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        'auth/login',
        data: {'email': email, 'password': password},
      );
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        final token = response.data['token'];
        final userId = response.data['user_id'].toString();
        final userName = response.data['name'] ?? response.data['email'] ?? '';
        
        await secureStorage.write(key: _tokenKey, value: token);
        await sharedPreferences.setString(_userIdKey, userId);
        await sharedPreferences.setString(_userNameKey, userName);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Login failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? 'Login error');
    }
  }

  Future<void> register(String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        'auth/register',
        data: {'email': email, 'password': password},
      );
      
      if ((response.statusCode == 200 || response.statusCode == 201) && response.data['success'] == true) {
        final token = response.data['token'];
        final userId = response.data['user_id'].toString();
        final userName = response.data['name'] ?? response.data['email'] ?? '';
        
        await secureStorage.write(key: _tokenKey, value: token);
        await secureStorage.write(key: _userIdKey, value: userId);
        await sharedPreferences.setString(_userNameKey, userName);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Registration failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? 'Registration error');
    }
  }

  Future<void> logout() async {
    await secureStorage.delete(key: _tokenKey);
    await secureStorage.delete(key: _userIdKey);
    await sharedPreferences.remove(_userNameKey);
  }
}
