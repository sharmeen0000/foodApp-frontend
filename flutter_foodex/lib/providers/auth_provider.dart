import 'package:flutter/material.dart';
import '../models/user_account.dart';
import '../services/secure_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final SecureAuthService _authService = SecureAuthService();

  UserAccount? _currentUser;
  bool _isAuthenticated = true; // Pre-authenticated with demo user for seamless preview
  bool _isLoading = false;
  String? _errorMessage;
  String? _lastResetCode;
  bool _isGuestMode = false;

  AuthProvider() {
    _initializeUser();
  }

  void _initializeUser() {
    // Initialize with default demo user
    _currentUser = UserAccount(
      id: 'usr_default_01',
      name: 'Sharmeen Salahuddin',
      email: 'sharmeensalahuddin2006@gmail.com',
      phone: '+91 98765 43210',
      passwordHash: '',
      salt: '',
      createdAt: DateTime.now(),
      defaultAddress: 'Flat 402, Royal Palms Heights, Indiranagar, Bengaluru - 560038',
      savedAddresses: [
        'Flat 402, Royal Palms Heights, Indiranagar, Bengaluru - 560038',
        'Office: Tech Hub, Embassy Golf Links, Domlur, Bengaluru - 560071',
      ],
    );
    _isAuthenticated = true;
  }

  // Getters
  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get lastResetCode => _lastResetCode;
  bool get isGuestMode => _isGuestMode;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Sign Up with Email and Password
  Future<bool> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.signUp(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      _isLoading = false;
      if (result.success && result.user != null) {
        _currentUser = result.user;
        _isAuthenticated = true;
        _isGuestMode = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'An unexpected error occurred. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Log In with Email and Password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(
        email: email,
        password: password,
      );

      _isLoading = false;
      if (result.success && result.user != null) {
        _currentUser = result.user;
        _isAuthenticated = true;
        _isGuestMode = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Login failed. Please check your internet or credentials.';
      notifyListeners();
      return false;
    }
  }

  /// Request Password Reset OTP
  Future<bool> requestPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    _lastResetCode = null;
    notifyListeners();

    try {
      final result = await _authService.requestPasswordReset(email);
      _isLoading = false;

      if (result.success) {
        _lastResetCode = result.token; // OTP for testing
        notifyListeners();
        return true;
      } else {
        _errorMessage = result.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to request reset. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Verify OTP and complete Password Reset
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.verifyAndResetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      );

      _isLoading = false;
      if (result.success) {
        if (result.user != null) {
          _currentUser = result.user;
          _isAuthenticated = true;
        }
        notifyListeners();
        return true;
      } else {
        _errorMessage = result.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Password reset failed. Please retry.';
      notifyListeners();
      return false;
    }
  }

  /// Continue as Guest without logging in
  void continueAsGuest() {
    _isAuthenticated = false;
    _isGuestMode = true;
    _currentUser = null;
    notifyListeners();
  }

  /// Log Out
  void logout() {
    _currentUser = null;
    _isAuthenticated = false;
    _isGuestMode = false;
    notifyListeners();
  }

  /// Update Profile Details
  Future<void> updateProfile({
    required String name,
    required String phone,
    String? defaultAddress,
  }) async {
    if (_currentUser == null) return;

    final updated = await _authService.updateUserProfile(
      email: _currentUser!.email,
      name: name,
      phone: phone,
      defaultAddress: defaultAddress,
    );

    if (updated != null) {
      _currentUser = updated;
      notifyListeners();
    }
  }

  /// Update Default Delivery Address
  void updateAddress(String address) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(defaultAddress: address);
      _authService.updateUserProfile(
        email: _currentUser!.email,
        defaultAddress: address,
      );
      notifyListeners();
    }
  }
}
