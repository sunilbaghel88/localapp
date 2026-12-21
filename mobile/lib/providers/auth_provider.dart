import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../models/user.dart';
import '../providers/locale_provider.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  User? _user;
  bool _isLoading = true;
  String? _error;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _loadStoredUser();
  }

  Future<void> _loadStoredUser() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(tokenKey);
      if (token != null && token.isNotEmpty) {
        _user = await _api.getCurrentUser();
      } else {
        _user = null;
      }
    } catch (_) {
      _user = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _api.login(email, password);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          e.response?.data?['message'] ??
          e.response?.data?['errors']?['email']?[0] ??
          currentL10n.loginFailed;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> requestEmailOtp(String email) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      await _api.requestLoginOtp(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          e.response?.data?['message'] ??
          e.response?.data?['errors']?['email']?[0] ??
          currentL10n.failedToSendOtp;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithOtp(String email, String otp) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _api.loginWithOtp(email, otp);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          e.response?.data?['message'] ??
          e.response?.data?['errors']?['otp']?[0] ??
          e.response?.data?['errors']?['email']?[0] ??
          currentL10n.otpLoginFailed;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String? _firstApiError(DioException e, [List<String> fields = const []]) {
    final data = e.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map) {
        for (final field in fields) {
          final value = errors[field];
          if (value is List && value.isNotEmpty) return value.first.toString();
          if (value is String && value.isNotEmpty) return value;
        }
        if (errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
          if (first is String) return first;
        }
      }
      if (data['message'] is String) return data['message'] as String;
    }
    return null;
  }

  Future<bool> requestSmsOtp(String phone, {String purpose = 'login'}) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      await _api.requestSmsOtp(phone, purpose: purpose);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          _firstApiError(e, const ['phone']) ?? currentL10n.failedToSendOtp;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithSmsOtp(String phone, String otp) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _api.loginWithSmsOtp(phone, otp);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          _firstApiError(e, const ['otp', 'phone']) ??
          currentL10n.otpLoginFailed;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerWithSmsOtp({
    required String firstName,
    required String lastName,
    required String phone,
    required String otp,
    String? email,
  }) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _api.registerWithSmsOtp(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        otp: otp,
        email: email,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          _firstApiError(e, const [
            'otp',
            'phone',
            'first_name',
            'last_name',
            'email',
          ]) ??
          currentL10n.registrationFailed;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
    String firstName,
    String lastName,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _api.register(
        firstName,
        lastName,
        email,
        password,
        passwordConfirmation,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, data['token'] as String);
      _user = User.fromJson(data['user'] as Map<String, dynamic>);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      final err = e.response?.data;
      if (err != null && err['errors'] != null) {
        final errors = err['errors'] as Map<String, dynamic>;
        final first = errors.values.first;
        _error = first is List
            ? (first.isNotEmpty
                  ? first.first.toString()
                  : currentL10n.registrationFailed)
            : first.toString();
      } else {
        _error = err?['message'] ?? currentL10n.registrationFailed;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshUser() async {
    try {
      _user = await _api.getCurrentUser();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> updateProfile({
    required String name,
    String? email,
    required String phone,
  }) async {
    _error = null;
    notifyListeners();
    try {
      _user = await _api.updateProfile(name: name, email: email, phone: phone);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          _firstApiError(e, const ['name', 'email', 'phone']) ??
          currentL10n.couldNotUpdateProfile;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    _error = null;
    notifyListeners();
    try {
      await _api.updatePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error =
          _firstApiError(e, const [
            'current_password',
            'password',
            'password_confirmation',
          ]) ??
          currentL10n.couldNotUpdatePassword;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
