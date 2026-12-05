import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mental_health_founder_app/services/auth_service.dart';
import 'package:mental_health_founder_app/services/secure_storage_service.dart';

void main() {
  group('AuthService Executive Authentication & Secure Storage Tests', () {
    late InMemorySecureStorage mockStorage;

    setUp(() {
      mockStorage = InMemorySecureStorage();
    });

    test('1. Login success persists access and refresh tokens to secure storage', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/login') {
          final body = jsonDecode(request.body);
          if (body['username'] == 'admin@mha.com' && body['password'] == 'Secret123') {
            return http.Response(
              jsonEncode({
                'success': true,
                'status': 200,
                'message': 'Login successful',
                'data': {
                  'accessToken': 'valid_access_jwt',
                  'refreshToken': 'valid_refresh_jwt',
                  'userId': 'admin_123',
                }
              }),
              200,
            );
          }
        }
        return http.Response(jsonEncode({'success': false, 'message': 'Unauthorized'}), 401);
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      final result = await auth.login('admin@mha.com', 'Secret123');

      expect(result['success'], true);
      expect(auth.isAuthenticated, true);
      expect(auth.token, 'valid_access_jwt');
      expect(auth.refreshToken, 'valid_refresh_jwt');

      // Verify tokens are stored in secure storage
      expect(await mockStorage.read(key: 'founder_access_token'), 'valid_access_jwt');
      expect(await mockStorage.read(key: 'founder_refresh_token'), 'valid_refresh_jwt');
    });

    test('2. Login failure rejects invalid credentials and leaves storage empty', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'status': 401,
            'message': 'Invalid admin credentials',
            'error': 'Unauthorized',
          }),
          401,
        );
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.clearSession();

      final result = await auth.login('admin@mha.com', 'WrongPass');

      expect(result['success'], false);
      expect(auth.isAuthenticated, false);
      expect(await mockStorage.read(key: 'founder_access_token'), isNull);
    });

    test('3. Session restores securely from storage on application restart (init)', () async {
      // Pre-populate secure storage simulating previous login
      await mockStorage.write(key: 'founder_access_token', value: 'restored_access_token');
      await mockStorage.write(key: 'founder_refresh_token', value: 'restored_refresh_token');
      await mockStorage.write(key: 'founder_admin_id', value: 'admin_restored');
      await mockStorage.write(key: 'founder_admin_role', value: 'founder');

      final auth = AuthService(storage: mockStorage);
      final restored = await auth.init();

      expect(restored, true);
      expect(auth.isAuthenticated, true);
      expect(auth.token, 'restored_access_token');
      expect(auth.refreshToken, 'restored_refresh_token');
      expect(auth.authHeaders['Authorization'], 'Bearer restored_access_token');
    });

    test('4. Token refresh calls /api/token/refresh and updates secure storage', () async {
      await mockStorage.write(key: 'founder_refresh_token', value: 'active_refresh_token');

      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/token/refresh') {
          final body = jsonDecode(request.body);
          if (body['refreshToken'] == 'active_refresh_token') {
            return http.Response(
              jsonEncode({
                'success': true,
                'status': 200,
                'message': 'Access token refreshed successfully',
                'data': {'access_token': 'newly_minted_access_jwt'}
              }),
              200,
            );
          }
        }
        return http.Response(jsonEncode({'success': false, 'message': 'Invalid token'}), 401);
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.init();

      final refreshed = await auth.refreshSession();

      expect(refreshed, true);
      expect(auth.token, 'newly_minted_access_jwt');
      expect(await mockStorage.read(key: 'founder_access_token'), 'newly_minted_access_jwt');
    });

    test('5. Logout calls backend /api/logout and wipes all secure storage', () async {
      await mockStorage.write(key: 'founder_access_token', value: 'token_to_purge');
      await mockStorage.write(key: 'founder_refresh_token', value: 'refresh_to_purge');
      await mockStorage.write(key: 'founder_admin_role', value: 'founder');

      bool logoutEndpointHit = false;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/logout') {
          logoutEndpointHit = true;
          return http.Response(
            jsonEncode({'success': true, 'message': 'Logged out successfully'}),
            200,
          );
        }
        return http.Response('Not Found', 404);
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.init();
      await auth.logout();

      expect(logoutEndpointHit, true);
      expect(auth.isAuthenticated, false);
      expect(auth.token, isNull);
      expect(await mockStorage.read(key: 'founder_access_token'), isNull);
      expect(await mockStorage.read(key: 'founder_refresh_token'), isNull);
    });

    test('6. Expired / revoked refresh token triggers clearSession and returns false', () async {
      await mockStorage.write(key: 'founder_refresh_token', value: 'revoked_refresh_token');

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'status': 403,
            'message': 'Refresh token mismatch',
          }),
          403,
        );
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.init();

      final result = await auth.refreshSession();

      expect(result, false);
      expect(auth.isAuthenticated, false);
      expect(await mockStorage.read(key: 'founder_access_token'), isNull);
      expect(await mockStorage.read(key: 'founder_refresh_token'), isNull);
    });

    test('7. Concurrent refresh requests share a single network call without race conditions', () async {
      await mockStorage.write(key: 'founder_refresh_token', value: 'concurrent_refresh_token');

      int refreshCallCount = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/token/refresh') {
          refreshCallCount++;
          // Simulate network latency
          await Future.delayed(const Duration(milliseconds: 20));
          return http.Response(
            jsonEncode({
              'success': true,
              'status': 200,
              'data': {'access_token': 'deduplicated_access_token'}
            }),
            200,
          );
        }
        return http.Response('Unauthorized', 401);
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.init();

      // Launch 3 simultaneous refresh operations
      final results = await Future.wait([
        auth.refreshSession(),
        auth.refreshSession(),
        auth.refreshSession(),
      ]);

      expect(results, [true, true, true]);
      expect(refreshCallCount, 1); // Exactly 1 network call made!
      expect(auth.token, 'deduplicated_access_token');
    });

    test('8. Non-founder/patient role login is denied and session stays cleared', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'status': 200,
            'data': {
              'accessToken': 'patient_jwt',
              'refreshToken': 'patient_refresh',
              'userId': 'patient_1',
              'role': 'user',
            }
          }),
          200,
        );
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.clearSession();
      final res = await auth.login('patient@nivara.in', 'Pass@123');
      expect(res['success'], false);
      expect(auth.isAuthenticated, false);
      expect(await mockStorage.read(key: 'founder_access_token'), isNull);
    });

    test('9. Network failure on login returns safe error without throwing', () async {
      final mockClient = MockClient((request) async {
        throw Exception('SocketException: Network unreachable');
      });
      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.clearSession();
      final res = await auth.login('founder@nivara.in', 'Pass@123');
      expect(res['success'], false);
      expect(res['message'], contains('Network error'));
    });

    test('10. authenticatedGet calls /api/founder-os/metrics and refreshes on 401', () async {
      await mockStorage.write(key: 'founder_access_token', value: 'expired_tok');
      await mockStorage.write(key: 'founder_refresh_token', value: 'valid_ref');
      await mockStorage.write(key: 'founder_admin_role', value: 'founder');

      int metricsCalls = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/founder-os/metrics') {
          metricsCalls++;
          if (metricsCalls == 1) {
            return http.Response('Unauthorized', 401);
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'metrics': {'totalActiveTenants': 4, 'globalMRR': 125000.0},
            }),
            200,
          );
        }
        if (request.url.path == '/api/token/refresh') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'access_token': 'fresh_tok'},
            }),
            200,
          );
        }
        return http.Response('Not Found', 404);
      });

      final auth = AuthService(storage: mockStorage, client: mockClient);
      await auth.init();
      final resp = await auth.authenticatedGet('/api/founder-os/metrics');
      expect(resp.statusCode, 200);
      expect(metricsCalls, 2);
      expect(jsonDecode(resp.body)['metrics']['totalActiveTenants'], 4);
    });
  });
}
