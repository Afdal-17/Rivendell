import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;

  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isKasir => _user?.isKasir ?? false;

  Future<void> checkAuth() async {
    _isLoggedIn = await AuthService.isLoggedIn();
    if (_isLoggedIn) {
      // Validate token by hitting profile endpoint
      final profile = await AuthService.getProfile();
      if (profile['success'] == true) {
        _user = await AuthService.getSavedUser();
      } else {
        // Token invalid/expired
        await AuthService.logoutLocally();
        _isLoggedIn = false;
        _user = null;
      }
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await AuthService.login(username, password, role);

      _isLoading = false;
      if (result['success'] == true) {
        _user = User.fromJson(result['data']['user']);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Login gagal';
        if (result['errors'] != null) {
          final errors = result['errors'] as Map<String, dynamic>;
          _error = errors.values.first is List
              ? (errors.values.first as List).first
              : errors.values.first.toString();
        }
        notifyListeners();
        return false;
      }
    } catch (e, stacktrace) {
      debugPrint('Login Error: $e\n$stacktrace');
      _isLoading = false;
      _error = 'System Error: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String nama, String username, String password, String passwordConfirmation) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await AuthService.register(nama, username, password, passwordConfirmation);

      _isLoading = false;
      if (result['success'] == true) {
        _user = User.fromJson(result['data']['user']);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Gagal mendaftar';
        if (result['errors'] != null) {
          final errors = result['errors'] as Map<String, dynamic>;
          _error = errors.values.first is List
              ? (errors.values.first as List).first
              : errors.values.first.toString();
        }
        notifyListeners();
        return false;
      }
    } catch (e, stacktrace) {
      debugPrint('Register Error: $e\n$stacktrace');
      _isLoading = false;
      _error = 'System Error: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await AuthService.logout();
    _user = null;
    _isLoggedIn = false;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logoutLocally() async {
    await AuthService.logoutLocally();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  /// Update profil user (nama, email, foto)
  Future<Map<String, dynamic>> updateProfile({
    XFile? foto,
    String? nama,
    String? username,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await AuthService.updateProfile(
      foto: foto,
      nama: nama,
      username: username,
    );

    _isLoading = false;
    if (result['success'] == true && result['data'] != null) {
      _user = User.fromJson(result['data']);
      notifyListeners();
    }
    return result;
  }

  /// Refresh data user dari cache lokal
  Future<void> refreshUser() async {
    _user = await AuthService.getSavedUser();
    notifyListeners();
  }

  /// Ganti Role untuk Demo
  Future<Map<String, dynamic>> switchRole() async {
    _isLoading = true;
    notifyListeners();

    final result = await AuthService.switchRole();
    
    _isLoading = false;
    if (result['success'] == true && result['data'] != null) {
      _user = User.fromJson(result['data']);
    }
    notifyListeners();
    return result;
  }
}
