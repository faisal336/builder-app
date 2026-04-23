import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Map<String, dynamic>? _currentUser;

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  String get userRole => _currentUser?['role'] ?? 'worker';
  String get userName => _currentUser?['name'] ?? '';

  Future<bool> login(String phone, String pin) async {
    try {
      final response = await _api.login(phone, pin);
      final token = response['token'];
      final user = response['user'];

      await _storage.write(key: AppConfig.tokenKey, value: token);
      await _storage.write(key: AppConfig.userKey, value: jsonEncode(user));

      _currentUser = user;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } finally {
      await _storage.delete(key: AppConfig.tokenKey);
      await _storage.delete(key: AppConfig.userKey);
      _currentUser = null;
    }
  }

  Future<bool> tryAutoLogin() async {
    final token = await _storage.read(key: AppConfig.tokenKey);
    if (token == null) return false;

    try {
      final userData = await _storage.read(key: AppConfig.userKey);
      if (userData != null) {
        _currentUser = jsonDecode(userData);
      }

      // Verify token is still valid
      final user = await _api.getUser();
      _currentUser = user;
      await _storage.write(key: AppConfig.userKey, value: jsonEncode(user));
      return true;
    } catch (e) {
      // Token expired, clear it
      await _storage.delete(key: AppConfig.tokenKey);
      await _storage.delete(key: AppConfig.userKey);
      _currentUser = null;
      return false;
    }
  }

  Future<bool> hasStoredCredentials() async {
    final token = await _storage.read(key: AppConfig.tokenKey);
    return token != null;
  }
}
