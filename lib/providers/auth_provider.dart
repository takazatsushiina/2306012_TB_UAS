import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../core/storage/token_storage.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _status == AuthStatus.authenticated;
  bool get isAdmin => _user?.isAdmin ?? TokenStorage.isAdmin();
  String? get userId => _user?.id ?? TokenStorage.getUserId();

  /// Check stored token and validate with API
  Future<void> checkAuth() async {
    if (!TokenStorage.isLoggedIn()) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    _status = AuthStatus.loading;
    notifyListeners();

    final result = await _repository.getProfile();
    result.when(
      success: (user) {
        _user = user;
        _status = AuthStatus.authenticated;
      },
      failure: (message, statusCode) {
        // Token expired or invalid
        _status = AuthStatus.unauthenticated;
        TokenStorage.clearAuth();
      },
    );
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.register(
      email: email,
      password: password,
      fullName: fullName,
    );

    return result.when(
      success: (user) {
        _status = AuthStatus.unauthenticated; // Must login after register
        notifyListeners();
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.login(
      email: email,
      password: password,
    );

    return result.when(
      success: (user) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    final result = await _repository.updateProfile(
      fullName: fullName,
      phone: phone,
      avatarUrl: avatarUrl,
    );

    return result.when(
      success: (user) {
        _user = user;
        notifyListeners();
        return true;
      },
      failure: (message, _) {
        _errorMessage = message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<void> refreshProfile() async {
    final result = await _repository.getProfile();
    result.when(
      success: (user) {
        _user = user;
        notifyListeners();
      },
      failure: (_, __) {},
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
