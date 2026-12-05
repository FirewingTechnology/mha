import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstract contract for secure credential storage.
/// Implementations must guarantee that sensitive tokens are never stored
/// in plain, unencrypted SharedPreferences.
abstract class ISecureStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> deleteAll();
}

/// In-memory secure storage adapter for isolated unit tests.
class InMemorySecureStorage implements ISecureStorage {
  final Map<String, String> _vault = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _vault[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _vault[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _vault.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _vault.clear();
  }
}

/// Persistent Secure Storage Manager backed by Android Keystore / iOS Keychain.
class SecureStorageService implements ISecureStorage {
  static final SecureStorageService _instance =
      SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  @override
  Future<void> write({required String key, required String value}) async {
    await _secureStorage.write(key: key, value: value);
  }

  @override
  Future<String?> read({required String key}) async {
    return _secureStorage.read(key: key);
  }

  @override
  Future<void> delete({required String key}) async {
    await _secureStorage.delete(key: key);
  }

  @override
  Future<void> deleteAll() async {
    await _secureStorage.deleteAll();
  }
}
