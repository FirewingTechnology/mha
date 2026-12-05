import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import '../../config/app_config.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late Dio dio;
  final SecureStorage _storage = SecureStorage();

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: const Duration(milliseconds: AppConfig.connectionTimeout),
      receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeout),
      contentType: 'application/json',
    ));

    dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Token expired, attempt refresh
          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the original request with the new token
            final opts = e.requestOptions;
            final token = await _storage.getAccessToken();
            opts.headers['Authorization'] = 'Bearer $token';
            
            try {
              final cloneReq = await dio.request(
                opts.path,
                options: Options(
                  method: opts.method,
                  headers: opts.headers,
                ),
                data: opts.data,
                queryParameters: opts.queryParameters,
              );
              return handler.resolve(cloneReq);
            } catch (err) {
              return handler.next(e);
            }
          }
        }
        return handler.next(e);
      },
    ));
  }

  static void Function()? onSessionExpired;
  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      // Create a new temporary Dio instance to avoid interceptor loop
      final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiUrl));
      final response = await refreshDio.post(AppConfig.refreshTokenEndpoint, data: {
        'refreshToken': refreshToken
      });
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>? ?? {};
        final newAccessToken = (data['access_token'] ?? data['accessToken'])?.toString();
        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await _storage.saveAccessToken(newAccessToken);
          return true;
        }
      }
    } catch (_) {
      await _storage.clearAll();
      onSessionExpired?.call();
    }
    return false;
  }
}
