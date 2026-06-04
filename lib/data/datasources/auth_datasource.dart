import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';

class AuthDataSource {
  final Dio _dio = ApiClient.instance.dio;

  /// Login with mobile number and password.
  Future<UserModel> login({
    required String mobileNumber,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.loginEndpoint,
        data: {
          'mobile_number': mobileNumber,
          'password': password,
        },
      );
      final data = response.data;
      debugPrint('Login raw response : $data');
      // Extract token from response
      final userData = data['user'] ?? data['data'] ?? data;
      final token = data['token'] ?? userData['token'];
      if (token != null) {
        userData['token'] = token;
      }
      return UserModel.fromJson(userData is Map<String, dynamic> ? userData : {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Register new user account.
  Future<void> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String address,
    required String dob,
    required String mobileNumber,
    required String location,
    required String doj,
    required String password,
  }) async {
    try {
      await _dio.post(
        '/register',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'address': address,
          'dob': dob,
          'mobile_number': mobileNumber,
          'location': location,
          'doj': doj,
          'password': password,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
