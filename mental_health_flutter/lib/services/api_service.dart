import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  
  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // ✅ SECURITY FIX: Mutex to prevent concurrent token refresh requests
  bool _isRefreshingToken = false;
  late Future<bool> _tokenRefreshFuture;
  
  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiUrl,
        connectTimeout: const Duration(milliseconds: AppConfig.connectionTimeout),
        receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeout),
        // Don't hardcode Content-Type header - let Dio set it based on request type
        // FormData requests need multipart/form-data, not application/json
        headers: {
          'Accept': 'application/json',
        },
      ),
    );
    
    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add access token to headers
          final token = await getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Handle token expiration
          if (error.response?.statusCode == 401) {
            // Try to refresh token (with race condition prevention)
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the request
              final token = await getAccessToken();
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              return handler.resolve(await _dio.fetch(error.requestOptions));
            }
          }
          return handler.next(error);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
      ),
    );
    
    // Add logging interceptor in debug mode
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        requestHeader: true,
        responseHeader: false,
      ),
    );
  }
  
  Dio get dio => _dio;
  
  // Token management
  Future<String?> getAccessToken() async {
    return await _storage.read(key: AppConfig.accessTokenKey);
  }
  
  Future<void> setAccessToken(String token) async {
    await _storage.write(key: AppConfig.accessTokenKey, value: token);
  }
  
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConfig.refreshTokenKey);
  }
  
  Future<void> setRefreshToken(String token) async {
    await _storage.write(key: AppConfig.refreshTokenKey, value: token);
  }
  
  Future<void> clearTokens() async {
    await _storage.delete(key: AppConfig.accessTokenKey);
    await _storage.delete(key: AppConfig.refreshTokenKey);
  }
  
  Future<bool> _refreshToken() async {
    // ✅ SECURITY FIX: Prevent concurrent token refresh requests (race condition fix)
    // If a refresh is already in progress, wait for its result instead of starting a new one
    if (_isRefreshingToken) {
      try {
        return await _tokenRefreshFuture;
      } catch (e) {
        return false;
      }
    }
    
    // Mark that we're now refreshing
    _isRefreshingToken = true;
    
    try {
      _tokenRefreshFuture = _performTokenRefresh();
      final result = await _tokenRefreshFuture;
      return result;
    } finally {
      // Always reset the flag when done
      _isRefreshingToken = false;
    }
  }
  
  Future<bool> _performTokenRefresh() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return false;
      
      final response = await _dio.post(
        AppConfig.refreshTokenEndpoint,
        data: {'refresh_token': refreshToken},
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['access_token'] != null) {
          await setAccessToken(data['access_token']);
          if (data['refresh_token'] != null) {
            await setRefreshToken(data['refresh_token']);
          }
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  
  // Generic API methods
  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  Future<Response> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  Future<Response> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  Future<Response> delete(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  Future<Response> patch(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  String _cleanErrorMessage(dynamic messageObj) {
    if (messageObj == null) return 'An error occurred';
    String msg = messageObj.toString();
    
    // Check if the message is a stringified Python dict or JSON from the backend
    if (msg.startsWith('{')) {
      // Try single quotes (Python dict string representation)
      final matchSingle = RegExp(r"'message':\s*'([^']+)'").firstMatch(msg);
      if (matchSingle != null && matchSingle.groupCount >= 1) {
        return matchSingle.group(1)!;
      }
      
      // Try double quotes (JSON representation)
      final matchDouble = RegExp(r'"message":\s*"([^"]+)"').firstMatch(msg);
      if (matchDouble != null && matchDouble.groupCount >= 1) {
        return matchDouble.group(1)!;
      }
      
      // Try unquoted keys (Dart Map toString representation)
      final matchUnquoted = RegExp(r"message:\s*([^,}]+)").firstMatch(msg);
      if (matchUnquoted != null && matchUnquoted.groupCount >= 1) {
        return matchUnquoted.group(1)!.trim();
      }
    }
    
    return msg;
  }

  String _handleError(DioException error) {
    String errorMessage = 'An error occurred';
    
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      errorMessage = 'Connection timeout. Please check your internet connection.';
    } else if (error.type == DioExceptionType.badResponse) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      
      if (data is Map && data.containsKey('message')) {
        errorMessage = _cleanErrorMessage(data['message']);
      } else if (data is Map && data.containsKey('detail')) {
        errorMessage = _cleanErrorMessage(data['detail']);
      } else {
        switch (statusCode) {
          case 400:
            errorMessage = 'Bad request';
            break;
          case 401:
            errorMessage = 'Unauthorized. Please login again.';
            break;
          case 403:
            errorMessage = 'Forbidden. You don\'t have permission.';
            break;
          case 404:
            errorMessage = 'Resource not found';
            break;
          case 500:
            errorMessage = 'Internal server error';
            break;
          default:
            errorMessage = 'Error: $statusCode';
        }
      }
    } else if (error.type == DioExceptionType.cancel) {
      errorMessage = 'Request cancelled';
    } else {
      errorMessage = 'Network error. Please check your internet connection.';
    }
    
    return errorMessage;
  }
}

final apiClientProvider = Provider<ApiService>((ref) {
  return ApiService();
});
