import 'package:dio/dio.dart';
import 'package:mental_health_flutter/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/profile_model.dart';
import 'package:mental_health_flutter/features/profile/data/models/profile_model.dart';
import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';

final profileRepositoryProvider = Provider<ProfileRepositoryImpl>((ref) {
  final apiService = ref.watch(apiClientProvider);
  return ProfileRepositoryImpl(apiService.dio);
});

class ProfileRepositoryImpl {
  final Dio _dio;

  ProfileRepositoryImpl(this._dio);

  Future<ProfileModel> getProfile(User user) async {
    // Determine correct endpoint based on role
    final role = user.role;
    String idToUse = user.id ?? '';
    
    if (role == 'psychiatrist' && user.psychiatristId != null) {
      idToUse = user.psychiatristId!;
    } else if ((role == 'counsellor' || role == 'counselor') && user.counselorId != null) {
      idToUse = user.counselorId!;
    } else if ((role == 'user' || role == 'patient') && user.patientId != null) {
      idToUse = user.patientId!;
    }

    String endpoint = '/patients/$idToUse';
    if (role == 'psychiatrist') {
      endpoint = '/psychiatrists/$idToUse';
    } else if (role == 'counsellor' || role == 'counselor') {
      endpoint = '/counsellors/$idToUse';
    }

    final res = await _dio.get(endpoint);
    return ProfileModel.fromJson(res.data['data'] ?? res.data);
  }

  Future<ProfileModel> updateProfile(User user, Map<String, dynamic> data) async {
    final role = user.role;
    String idToUse = user.id ?? '';
    
    if (role == 'psychiatrist' && user.psychiatristId != null) {
      idToUse = user.psychiatristId!;
    } else if ((role == 'counsellor' || role == 'counselor') && user.counselorId != null) {
      idToUse = user.counselorId!;
    } else if ((role == 'user' || role == 'patient') && user.patientId != null) {
      idToUse = user.patientId!;
    }

    String endpoint = '/patients/$idToUse';
    if (role == 'psychiatrist') {
      endpoint = '/psychiatrists/$idToUse';
    } else if (role == 'counsellor' || role == 'counselor') {
      endpoint = '/counsellors/$idToUse';
    }

    final res = await _dio.put(endpoint, data: data);
    return ProfileModel.fromJson(res.data['data'] ?? res.data);
  }
}
