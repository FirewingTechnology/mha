import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  static final SecureStorage _instance = SecureStorage._internal();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  factory SecureStorage() {
    return _instance;
  }

  SecureStorage._internal();

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyWorkspace = 'has_selected_workspace';
  static const _keyOnboarding = 'has_completed_onboarding';
  
  Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(key: _keyAccessToken, value: token);
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _keyAccessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: _keyRefreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _keyRefreshToken);
  }
  
  Future<void> setHasSelectedWorkspace(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyWorkspace, val);
  }

  Future<bool> getHasSelectedWorkspace() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyWorkspace) ?? false;
  }
  
  Future<void> setHasCompletedOnboarding(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarding, val);
  }

  Future<bool> getHasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboarding) ?? false;
  }

  Future<Map<String, dynamic>?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('user_data');
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
