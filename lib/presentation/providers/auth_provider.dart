import 'package:flutter/foundation.dart';
import 'package:zyromate/data/models/user_model.dart';
import 'package:zyromate/data/repositories/auth_repository.dart';


enum AuthState { idle, loading, success, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  AuthState _state = AuthState.idle;
  String? _errorMessage;
  UserModel? _currentUser;

  AuthState get state => _state;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _state == AuthState.loading;


  Future<bool> checkSession() async {
    final loggedIn = await _repository.isLoggedIn();
    if (loggedIn) {
      _currentUser = await _repository.getCachedUser();
      notifyListeners();
    }
    return loggedIn;
  }

  Future<bool> login({
    required String mobileNumber,
    required String password,
  }) async {
    _setState(AuthState.loading);
    try {
      _currentUser = await _repository.login(
        mobileNumber: mobileNumber,
        password: password,
      );
      _setState(AuthState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AuthState.error);
      return false;
    }
  }

  Future<bool> createAccount({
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
    _setState(AuthState.loading);
    try {
      await _repository.createAccount(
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
      _setState(AuthState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AuthState.error);
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    _setState(AuthState.idle);
  }

  void clearError() {
    _errorMessage = null;
    _setState(AuthState.idle);
  }

  void _setState(AuthState state) {
    _state = state;
    notifyListeners();
  }
}
