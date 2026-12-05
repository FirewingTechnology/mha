import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'secure_storage_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService({ISecureStorage? storage, http.Client? client}) {
    if (storage != null) _instance._storage = storage;
    if (client != null) _instance._client = client;
    return _instance;
  }
  AuthService._internal();

  ISecureStorage _storage = SecureStorageService();
  http.Client _client = http.Client();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mental-health-backend-5mt2.onrender.com',
  );

  static const String _keyAccessToken = 'founder_access_token';
  static const String _keyRefreshToken = 'founder_refresh_token';
  static const String _keyAdminId = 'founder_admin_id';
  static const String _keyAdminEmail = 'founder_admin_email';
  static const String _keyAdminRole = 'founder_admin_role';

  static const Set<String> allowedFounderRoles = {'founder', 'super_admin', 'admin'};

  String? _token;
  String? _refreshToken;
  String? _adminId;
  String? _adminEmail;
  String? _role;

  Completer<bool>? _refreshCompleter;

  bool get isAuthenticated => _token != null && _token!.isNotEmpty && isAuthorizedRole;
  bool get isAuthorizedRole => _role != null && allowedFounderRoles.contains(_role!.toLowerCase());
  String? get token => _token;
  String? get refreshToken => _refreshToken;
  String? get adminId => _adminId;
  String? get adminEmail => _adminEmail;
  String? get role => _role;

  Map<String, String> get authHeaders => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  /// Initialize and restore session from secure storage on application boot
  Future<bool> init() async {
    try {
      _token = await _storage.read(key: _keyAccessToken);
      _refreshToken = await _storage.read(key: _keyRefreshToken);
      _adminId = await _storage.read(key: _keyAdminId);
      _adminEmail = await _storage.read(key: _keyAdminEmail);
      _role = await _storage.read(key: _keyAdminRole);
      if (_token != null && _token!.isNotEmpty && !isAuthorizedRole) {
        await clearSession();
        return false;
      }
      return isAuthenticated;
    } catch (_) {
      await clearSession();
      return false;
    }
  }

  /// Authenticate against NIVARA backend /api/login endpoint with role='admin'
  Future<Map<String, dynamic>> login(String username, String password) async {
    final uri = Uri.parse('$baseUrl/api/login');
    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'role': 'admin',
          'username': username.trim(),
          'password': password,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        final data = body['data'] as Map<String, dynamic>? ?? {};
        final returnedRole = (data['role'] ?? 'admin').toString().toLowerCase();
        if (!allowedFounderRoles.contains(returnedRole)) {
          await clearSession();
          return {'success': false, 'message': 'Unauthorized: Founder or Admin role required.'};
        }

        _token = data['accessToken'] ?? data['token'];
        _refreshToken = data['refreshToken'];
        _adminId = data['userId'];
        _adminEmail = username.trim();
        _role = returnedRole;

        if (_token != null) await _storage.write(key: _keyAccessToken, value: _token!);
        if (_refreshToken != null) await _storage.write(key: _keyRefreshToken, value: _refreshToken!);
        if (_adminId != null) await _storage.write(key: _keyAdminId, value: _adminId!);
        if (_adminEmail != null) await _storage.write(key: _keyAdminEmail, value: _adminEmail!);
        await _storage.write(key: _keyAdminRole, value: _role!);

        return {'success': true, 'message': 'Authentication successful'};
      } else {
        final errorMsg = body['error'] ?? body['message'] ?? 'Authentication failed';
        return {'success': false, 'message': errorMsg.toString()};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error connecting to backend: $e'};
    }
  }

  /// Restore session via official backend endpoint: POST /api/token/refresh
  /// Guarantees that concurrent refresh requests share a single in-flight operation.
  Future<bool> refreshSession() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();
    try {
      final success = await _performRefresh();
      _refreshCompleter!.complete(success);
      return success;
    } catch (_) {
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<bool> _performRefresh() async {
    final tokenToRefresh = _refreshToken ?? await _storage.read(key: _keyRefreshToken);
    if (tokenToRefresh == null || tokenToRefresh.isEmpty) {
      await clearSession();
      return false;
    }

    final uri = Uri.parse('$baseUrl/api/token/refresh');
    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': tokenToRefresh}),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          final newAccessToken = body['data']['access_token'] ?? body['data']['accessToken'];
          if (newAccessToken != null) {
            _token = newAccessToken.toString();
            await _storage.write(key: _keyAccessToken, value: _token!);
            return true;
          }
        }
      }

      // If refresh rejected (401/403/revoked), clear invalid session
      await clearSession();
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Invalidate server session and clear local secure storage
  Future<void> logout() async {
    final currentRefreshToken = _refreshToken;
    if (currentRefreshToken != null) {
      try {
        final uri = Uri.parse('$baseUrl/api/logout');
        await _client.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $currentRefreshToken',
          },
        ).timeout(const Duration(seconds: 4));
      } catch (_) {
        // Silently continue local session cleanup even if network fails
      }
    }

    await clearSession();
  }

  /// Performs an authenticated GET request with automatic 401/403 token refresh & single retry.
  Future<http.Response> authenticatedGet(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    var response = await _client.get(uri, headers: authHeaders).timeout(const Duration(seconds: 15));
    if (response.statusCode == 401 || response.statusCode == 403) {
      final refreshed = await refreshSession();
      if (refreshed) {
        response = await _client.get(uri, headers: authHeaders).timeout(const Duration(seconds: 15));
      }
    }
    return response;
  }

  /// Wipes all memory and secure storage credentials
  Future<void> clearSession() async {
    _token = null;
    _refreshToken = null;
    _adminId = null;
    _adminEmail = null;
    _role = null;
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}
