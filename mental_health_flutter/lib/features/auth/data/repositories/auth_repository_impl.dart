import 'package:dio/dio.dart';
import 'package:mental_health_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl {
  final Dio _dio;

  AuthRepositoryImpl(this._dio);

  Future<Map<String, dynamic>> login(String username, String password, String role) async {
    final res = await _dio.post('/login', data: {
      'username': username,
      'password': password,
      'role': role,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phoneNumber,
    String? gender,
    String? dob,
    String? city,
    String? specialization,
    String? experienceYears,
    String? licenseNumber,
    String? shortBio,
    String? profilePhotoPath,
    String? governmentIdPath,
    String? certificatePath,
  }) async {
    final names = fullName.trim().split(' ');
    final firstName = names.isNotEmpty ? names.first : '';
    final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';
    
    final formData = FormData.fromMap({
      'email': email,
      'username': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (gender != null && gender.isNotEmpty) 'gender': gender,
      if (dob != null && dob.isNotEmpty) 'dateOfBirth': dob,
      if (specialization != null && specialization.isNotEmpty) 'specialization': specialization,
      if (experienceYears != null && experienceYears.isNotEmpty) 'experienceYears': experienceYears,
      if (licenseNumber != null && licenseNumber.isNotEmpty) 'licenseNumber': licenseNumber,
      if (shortBio != null && shortBio.isNotEmpty) 'shortBio': shortBio,
      if (profilePhotoPath != null && profilePhotoPath.isNotEmpty)
        'profilePhoto': await MultipartFile.fromFile(profilePhotoPath),
      if (governmentIdPath != null && governmentIdPath.isNotEmpty)
        'governmentId': await MultipartFile.fromFile(governmentIdPath),
      if (certificatePath != null && certificatePath.isNotEmpty)
        'certificate': await MultipartFile.fromFile(certificatePath),
    });
    
    final res = await _dio.post('/register', data: formData);
    return res.data;
  }

  Future<bool> sendMobileOtp(String phoneNumber, String role) async {
    final res = await _dio.post('/otp/send-mobile', data: {
      'phoneNumber': phoneNumber,
      'role': role,
    });
    return res.data['success'] == true;
  }

  Future<Map<String, dynamic>> verifyMobileOtp(String phoneNumber, String otp, String role) async {
    final res = await _dio.post('/otp/verify-mobile', data: {
      'phoneNumber': phoneNumber,
      'otp': otp,
      'role': role,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> googleLogin(String idToken, String role) async {
    final res = await _dio.post('/google', data: {
      'idToken': idToken,
      'role': role,
    });
    return res.data;
  }

  Future<bool> forgotPassword(String email) async {
    final res = await _dio.post('/forgot-password', data: {
      'email': email,
    });
    return res.data['success'] == true;
  }

  Future<bool> logout(String refreshToken) async {
    final res = await _dio.post('/logout', data: {
      'refreshToken': refreshToken,
    });
    return res.data['success'] == true;
  }

  Future<User> getProfile() async {
    final res = await _dio.get('/user/profile');
    final userData = res.data['data'] ?? res.data;
    return User.fromJson(userData);
  }
}
