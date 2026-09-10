import 'dart:convert';
import 'dart:math';
import '../models/user_account.dart';

/// Cryptographic helper implementing standard SHA-256 in pure Dart
class Sha256Helper {
  static const List<int> _k = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
  ];

  static int _rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xFFFFFFFF;
  static int _ch(int x, int y, int z) => (x & y) ^ (~x & z);
  static int _maj(int x, int y, int z) => (x & y) ^ (x & z) ^ (y & z);
  static int _sigma0(int x) => _rotr(x, 2) ^ _rotr(x, 13) ^ _rotr(x, 22);
  static int _sigma1(int x) => _rotr(x, 6) ^ _rotr(x, 11) ^ _rotr(x, 25);
  static int _gamma0(int x) => _rotr(x, 7) ^ _rotr(x, 18) ^ (x >> 3);
  static int _gamma1(int x) => _rotr(x, 17) ^ _rotr(x, 19) ^ (x >> 10);

  static String hash(String input) {
    final bytes = utf8.encode(input);
    final bitLength = bytes.length * 8;

    final padded = List<int>.from(bytes)..add(0x80);
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    for (int i = 7; i >= 0; i--) {
      padded.add((bitLength >> (i * 8)) & 0xFF);
    }

    int h0 = 0x6a09e667;
    int h1 = 0xbb67ae85;
    int h2 = 0x3c6ef372;
    int h3 = 0xa54ff53a;
    int h4 = 0x510e527f;
    int h5 = 0x9b05688c;
    int h6 = 0x1f83d9ab;
    int h7 = 0x5be0cd19;

    final w = List<int>.filled(64, 0);

    for (int chunk = 0; chunk < padded.length; chunk += 64) {
      for (int i = 0; i < 16; i++) {
        w[i] = (padded[chunk + i * 4] << 24) |
               (padded[chunk + i * 4 + 1] << 16) |
               (padded[chunk + i * 4 + 2] << 8) |
               (padded[chunk + i * 4 + 3]);
      }
      for (int i = 16; i < 64; i++) {
        final s0 = _gamma0(w[i - 15]);
        final s1 = _gamma1(w[i - 2]);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xFFFFFFFF;
      }

      int a = h0;
      int b = h1;
      int c = h2;
      int d = h3;
      int e = h4;
      int f = h5;
      int g = h6;
      int h = h7;

      for (int i = 0; i < 64; i++) {
        final t1 = (h + _sigma1(e) + _ch(e, f, g) + _k[i] + w[i]) & 0xFFFFFFFF;
        final t2 = (_sigma0(a) + _maj(a, b, c)) & 0xFFFFFFFF;
        h = g;
        g = f;
        f = e;
        e = (d + t1) & 0xFFFFFFFF;
        d = c;
        c = b;
        b = a;
        a = (t1 + t2) & 0xFFFFFFFF;
      }

      h0 = (h0 + a) & 0xFFFFFFFF;
      h1 = (h1 + b) & 0xFFFFFFFF;
      h2 = (h2 + c) & 0xFFFFFFFF;
      h3 = (h3 + d) & 0xFFFFFFFF;
      h4 = (h4 + e) & 0xFFFFFFFF;
      h5 = (h5 + f) & 0xFFFFFFFF;
      h6 = (h6 + g) & 0xFFFFFFFF;
      h7 = (h7 + h) & 0xFFFFFFFF;
    }

    return [h0, h1, h2, h3, h4, h5, h6, h7]
        .map((val) => val.toRadixString(16).padLeft(8, '0'))
        .join('');
  }
}

class AuthResult {
  final bool success;
  final String message;
  final UserAccount? user;
  final String? token;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });
}

class PasswordResetToken {
  final String email;
  final String otpCode;
  final DateTime expiresAt;

  PasswordResetToken({
    required this.email,
    required this.otpCode,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Secure Authentication Service with salted hashing and local persistence simulation
class SecureAuthService {
  static final SecureAuthService _instance = SecureAuthService._internal();
  factory SecureAuthService() => _instance;

  final Map<String, UserAccount> _userStore = {};
  final Map<String, PasswordResetToken> _resetTokens = {};

  SecureAuthService._internal() {
    _seedDefaultUser();
  }

  void _seedDefaultUser() {
    const salt = 'foodex_salt_98324';
    final passwordHash = Sha256Helper.hash('FoodEx@123$salt');

    final defaultUser = UserAccount(
      id: 'usr_default_01',
      name: 'Sharmeen Salahuddin',
      email: 'sharmeensalahuddin2006@gmail.com',
      phone: '+91 98765 43210',
      passwordHash: passwordHash,
      salt: salt,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      defaultAddress: 'Flat 402, Royal Palms Heights, Indiranagar, Bengaluru - 560038',
      savedAddresses: [
        'Flat 402, Royal Palms Heights, Indiranagar, Bengaluru - 560038',
        'Office: Tech Hub, Embassy Golf Links, Domlur, Bengaluru - 560071',
      ],
    );

    _userStore[defaultUser.email.toLowerCase()] = defaultUser;
  }

  String _generateSalt() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Sign up with name, email, phone, and password
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    // Simulate brief network delay
    await Future.delayed(const Duration(milliseconds: 300));

    final normalizedEmail = email.trim().toLowerCase();
    if (_userStore.containsKey(normalizedEmail)) {
      return const AuthResult(
        success: false,
        message: 'An account with this email address already exists. Please login.',
      );
    }

    if (password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Password must be at least 6 characters long.',
      );
    }

    final salt = _generateSalt();
    final passwordHash = Sha256Helper.hash('$password$salt');

    final newUser = UserAccount(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      passwordHash: passwordHash,
      salt: salt,
      createdAt: DateTime.now(),
      defaultAddress: 'Indiranagar, Bengaluru - 560038',
      savedAddresses: ['Home: Indiranagar, Bengaluru - 560038'],
    );

    _userStore[normalizedEmail] = newUser;

    return AuthResult(
      success: true,
      message: 'Account created successfully! Welcome to FoodEx.',
      user: newUser,
      token: 'jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// Login with email and password
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final normalizedEmail = email.trim().toLowerCase();
    final user = _userStore[normalizedEmail];

    if (user == null) {
      return const AuthResult(
        success: false,
        message: 'No account found with this email. Please check or sign up.',
      );
    }

    final computedHash = Sha256Helper.hash('$password${user.salt}');
    if (computedHash != user.passwordHash) {
      return const AuthResult(
        success: false,
        message: 'Incorrect password. Please try again or tap "Forgot Password?".',
      );
    }

    return AuthResult(
      success: true,
      message: 'Logged in successfully!',
      user: user,
      token: 'jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// Request a password reset OTP code
  Future<AuthResult> requestPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final normalizedEmail = email.trim().toLowerCase();
    final user = _userStore[normalizedEmail];

    if (user == null) {
      return const AuthResult(
        success: false,
        message: 'No registered account found for this email address.',
      );
    }

    // Generate secure 6-digit OTP
    final random = Random.secure();
    final otp = '${100000 + random.nextInt(900000)}';

    _resetTokens[normalizedEmail] = PasswordResetToken(
      email: normalizedEmail,
      otpCode: otp,
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );

    return AuthResult(
      success: true,
      message: 'Password reset code sent! (Demo Code: $otp)',
      token: otp,
    );
  }

  /// Verify OTP and reset password securely
  Future<AuthResult> verifyAndResetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final normalizedEmail = email.trim().toLowerCase();
    final resetToken = _resetTokens[normalizedEmail];

    if (resetToken == null) {
      return const AuthResult(
        success: false,
        message: 'No active password reset request found for this email.',
      );
    }

    if (resetToken.isExpired) {
      _resetTokens.remove(normalizedEmail);
      return const AuthResult(
        success: false,
        message: 'The reset code has expired. Please request a new one.',
      );
    }

    if (resetToken.otpCode != code.trim()) {
      return const AuthResult(
        success: false,
        message: 'Invalid verification code. Please double check and re-enter.',
      );
    }

    if (newPassword.length < 6) {
      return const AuthResult(
        success: false,
        message: 'New password must be at least 6 characters long.',
      );
    }

    final user = _userStore[normalizedEmail]!;
    final newSalt = _generateSalt();
    final newHash = Sha256Helper.hash('$newPassword$newSalt');

    final updatedUser = user.copyWith(
      passwordHash: newHash,
      salt: newSalt,
    );

    _userStore[normalizedEmail] = updatedUser;
    _resetTokens.remove(normalizedEmail);

    return AuthResult(
      success: true,
      message: 'Password reset successfully! You can now log in with your new password.',
      user: updatedUser,
    );
  }

  /// Update user profile
  Future<UserAccount?> updateUserProfile({
    required String email,
    String? name,
    String? phone,
    String? defaultAddress,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = _userStore[normalizedEmail];
    if (user == null) return null;

    final updated = user.copyWith(
      name: name,
      phone: phone,
      defaultAddress: defaultAddress,
    );

    _userStore[normalizedEmail] = updated;
    return updated;
  }
}
