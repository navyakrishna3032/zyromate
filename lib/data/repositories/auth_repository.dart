import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../datasources/auth_datasource.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class AuthRepository {
  final AuthDataSource _dataSource = AuthDataSource();

  Future<UserModel> login({
    required String mobileNumber,
    required String password,
  }) async {
    final user = await _dataSource.login(
      mobileNumber: mobileNumber,
      password: password,
    );
    // Persist session
    await _saveSession(user);
    return user;
  }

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
  }) {
    return _dataSource.createAccount(
      firstName: firstName,
      lastName: lastName,
      email: email,
      address: address,
      dob: dob,
      mobileNumber: mobileNumber,
      location: location,
      doj: doj,
      password: password,
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  Future<UserModel?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('cached_user');
    if (userJson == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await prefs.setString(AppConstants.keyUserId, user.id.toString());
    await prefs.setString(AppConstants.keyUserName, user.fullName);
    if (user.token != null) {
      await prefs.setString(AppConstants.keyToken, user.token!);
    }
    if (user.role != null) {
      await prefs.setString(AppConstants.keyUserRole, user.role!);
    }
    if (user.location != null) {
      await prefs.setString(AppConstants.keyUserLocation, user.location!);
    }
    await prefs.setString('cached_user', jsonEncode(user.toJson()));
  }
}
