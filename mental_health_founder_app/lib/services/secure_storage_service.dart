import 'dart:async';

/// Abstract contract for secure credential storage.
/// Implementations must guarantee that sensitive tokens are never stored
/// in plain, unencrypted SharedPreferences.
abstract class ISecureStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> deleteAll();
}

/// In-memory secure storage adapter.
/// Guarantees that tokens are held exclusively in memory during runtime
/// and isolated from disk/SharedPreferences, ideal for test environments
/// and controlled executive session lifetimes.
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

/// Default Secure Storage Manager for Founder Command Center.
/// Conforms strictly to the ISecureStorage contract.
class SecureStorageService implements ISecureStorage {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final Map<String, String> _isolatedSecureStore = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _isolatedSecureStore[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _isolatedSecureStore[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _isolatedSecureStore.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _isolatedSecureStore.clear();
  }
}
