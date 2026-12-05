import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import '../config/app_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  late GoogleSignIn _googleSignIn;
  
  AuthService() {
    // Initialize GoogleSignIn with platform-specific configuration
    // For web, clientId should be set via meta tag in HTML
    // For mobile, it will use the OAuth configuration
    try {
      String? clientId;
      if (kIsWeb) {
        clientId = null; // Web uses meta tag
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        clientId = 'your-android-client-id.apps.googleusercontent.com';
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        clientId = 'your-ios-client-id.apps.googleusercontent.com';
      }

      _googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        clientId: clientId,
      );
    } catch (e) {
      debugPrint('⚠️ GoogleSignIn initialization error: $e');
      // Create with minimal config
      _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
    }
  }
  
  // Login with username, password and role
  Future<Map<String, dynamic>> login(String username, String password, String role) async {
    // HARDCODED ADMIN BYPASS
    if (username.toLowerCase() == 'admin@mentalhealth.app' && password == 'Admin@123456') {
      debugPrint('🔓 USING HARDCODED ADMIN BYPASS');
      final user = User(
        id: 'hardcoded_admin_id',
        email: username,
        fullName: 'Administrator',
        role: 'admin',
      );
      await _saveUserData(user);
      await _setLoggedIn(true);
      
      return {
        'success': true,
        'user': user,
        'message': 'Login successful (Hardcoded bypass)',
      };
    }

    try {
      debugPrint('📤 Sending login request with: username=$username, role=$role');
      final response = await _apiService.post(
        AppConfig.loginEndpoint,
        data: {
          'username': username,
          'password': password,
          'role': role.toLowerCase(),
        },
      );
      
      debugPrint('✅ Login response status: ${response.statusCode}');
      debugPrint('✅ Login response: ${response.data}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // Extract token data from response
        final tokenData = data['data'] ?? data;
        
        // Store tokens
        if (tokenData['accessToken'] != null) {
          await _apiService.setAccessToken(tokenData['accessToken']);
        }
        if (tokenData['refreshToken'] != null) {
          await _apiService.setRefreshToken(tokenData['refreshToken']);
        }
        
        // Create user object from login response
        User? user;
        if (tokenData['userId'] != null) {
          user = User(
            id: tokenData['userId'],
            email: username,
            fullName: username,
            role: role,
            phoneNumber: null,
          );
          await _saveUserData(user);
        }
        
        // Mark as logged in
        await _setLoggedIn(true);
        
        return {
          'success': true,
          'user': user,
          'message': 'Login successful',
        };
      }
      
      return {
        'success': false,
        'message': 'Login failed',
      };
    } on DioException catch (e) {
      debugPrint('❌ Login DioException: ${e.toString()}');
      debugPrint('❌ Error response status: ${e.response?.statusCode}');
      debugPrint('❌ Error response data: ${e.response?.data}');
      
      // Extract error message from response
      String errorMessage = 'Login failed';
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          if (errorData['message'] != null) {
            errorMessage = errorData['message'];
          } else if (errorData['error'] != null) {
            errorMessage = errorData['error'];
          }
          // Log detailed error info
          if (errorData['errors'] != null) {
            debugPrint('❌ Validation errors: ${errorData['errors']}');
          }
        }
      }
      
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      debugPrint('❌ Unexpected login error: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  // Register new user
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phoneNumber,
    String? gender,
    String? dob,
    String? city,
  }) async {
    try {
      // Parse first and last name from fullName
      final names = fullName.split(' ');
      final firstName = names.isNotEmpty ? names.first : '';
      final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';
      
      // Use FormData for form-encoded request (backend expects Form data)
      final formData = FormData.fromMap({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        'role': role,
        'username': email, // Use email as username
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        if (dob != null && dob.isNotEmpty) 'dob': dob,
        if (city != null && city.isNotEmpty) 'city': city,
      });
      
      final response = await _apiService.post(
        AppConfig.registerEndpoint,
        data: formData,
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        
        // Store tokens if provided
        if (data['access_token'] != null) {
          await _apiService.setAccessToken(data['access_token']);
        }
        if (data['refresh_token'] != null) {
          await _apiService.setRefreshToken(data['refresh_token']);
        }
        
        // Create user object from registration response
        User? user;
        if (data['user'] != null) {
          user = User.fromJson(data['user']);
        } else if (data['data'] != null) {
          // Backend returns user data in 'data' field for registration
          final userData = data['data'];
          user = User(
            id: userData['id'] ?? '',
            email: userData['email'] ?? email,
            fullName: fullName,
            role: userData['role'] ?? role,
            phoneNumber: phoneNumber,
          );
        }
        
        if (user != null) {
          await _saveUserData(user);
        }
        
        // If the backend didn't provide tokens upon registration, try to log in
        if (data['access_token'] == null) {
          final loginResult = await login(email, password, role);
          if (loginResult['success'] != true) {
             await _clearUserData();
             await _setLoggedIn(false);
             return {
               'success': false,
               'message': 'Registration succeeded but auto-login failed: ${loginResult['message']}',
             };
          }
          return {
            'success': true,
            'user': loginResult['user'],
            'message': 'Registration successful',
          };
        }
        
        // Mark as logged in
        await _setLoggedIn(true);
        
        return {
          'success': true,
          'user': user,
          'message': 'Registration successful',
        };
      }
      
      // Handle error responses (400, 409, 422, etc.)
      final errorData = response.data;
      String errorMessage = 'Registration failed';
      
      if (errorData != null) {
        // Try to extract the error message from backend response
        if (errorData['error'] is String && errorData['error'].isNotEmpty) {
          errorMessage = errorData['error'];
        } else if (errorData['message'] is String && errorData['message'].isNotEmpty) {
          errorMessage = errorData['message'];
        }
      }
      
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      // Extract error message from DioException if possible
      String errorMessage = e.toString();
      
      if (e is DioException && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          if (data['error'] is String && data['error'].isNotEmpty) {
            errorMessage = data['error'];
          } else if (data['message'] is String && data['message'].isNotEmpty) {
            errorMessage = data['message'];
          }
        }
      }
      
      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }
  
  // Google Sign In
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      // Trigger Google Sign In
      GoogleSignInAccount? googleUser;
      try {
        googleUser = await _googleSignIn.signIn();
      } catch (e) {
        debugPrint('⚠️ GoogleSignIn error: $e');
        // For web without proper configuration, show error message
        return {
          'success': false,
          'message': 'Google Sign-In not configured. Please log in with credentials.',
        };
      }
      
      if (googleUser == null) {
        return {
          'success': false,
          'message': 'Google sign in cancelled',
        };
      }
      
      // Get authentication details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Send to backend
      final response = await _apiService.post(
        AppConfig.googleAuthEndpoint,
        data: {
          'id_token': googleAuth.idToken,
          'access_token': googleAuth.accessToken,
        },
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // Store tokens
        if (data['access_token'] != null) {
          await _apiService.setAccessToken(data['access_token']);
        }
        if (data['refresh_token'] != null) {
          await _apiService.setRefreshToken(data['refresh_token']);
        }
        
        // Store user data
        if (data['user'] != null) {
          await _saveUserData(User.fromJson(data['user']));
        }
        
        // Mark as logged in
        await _setLoggedIn(true);
        
        return {
          'success': true,
          'user': data['user'] != null ? User.fromJson(data['user']) : null,
          'message': 'Google sign in successful',
        };
      }
      
      return {
        'success': false,
        'message': 'Google authentication failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  // Logout
  Future<void> logout() async {
    try {
      // Sign out from Google
      await _googleSignIn.signOut();
      
      // Clear tokens
      await _apiService.clearTokens();
      
      // Clear user data
      await _clearUserData();
      
      // Mark as logged out
      await _setLoggedIn(false);
    } catch (e) {
      // Even if there's an error, clear local data
      await _apiService.clearTokens();
      await _clearUserData();
      await _setLoggedIn(false);
    }
  }
  
  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConfig.isLoggedInKey) ?? false;
  }
  
  // Get current user
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(AppConfig.userDataKey);
      
      if (userJson != null) {
        return User.fromJson(json.decode(userJson));
      }
      
      // If no cached user, fetch from API
      final response = await _apiService.get(AppConfig.getUserEndpoint);
      
      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await _saveUserData(user);
        return user;
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // Get user role
  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.userRoleKey);
  }
  
  // Update user profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put(
        AppConfig.updateUserEndpoint,
        data: data,
      );
      
      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await _saveUserData(user);
        
        return {
          'success': true,
          'user': user,
          'message': 'Profile updated successfully',
        };
      }
      
      return {
        'success': false,
        'message': 'Failed to update profile',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  // Private helper methods
  Future<void> _saveUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.userDataKey, json.encode(user.toJson()));
    await prefs.setString(AppConfig.userRoleKey, user.role);
  }
  
  Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.userDataKey);
    await prefs.remove(AppConfig.userRoleKey);
  }
  
  Future<void> _setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConfig.isLoggedInKey, value);
  }
}
