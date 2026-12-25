import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

/// Securely persists JWT tokens, user metadata, and optional remembered email.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const String _tokenKey = 'sewora_jwt_token';
  static const String _userKey = 'sewora_user_profile';
  static const String _rememberEmailKey = 'sewora_remembered_email';

  final FlutterSecureStorage _storage;

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _userKey, value: jsonEncode(user.toJson())),
    ]);
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<UserModel?> getUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRememberedEmail(String? email) async {
    if (email == null || email.trim().isEmpty) {
      await _storage.delete(key: _rememberEmailKey);
    } else {
      await _storage.write(key: _rememberEmailKey, value: email.trim());
    }
  }

  Future<String?> getRememberedEmail() => _storage.read(key: _rememberEmailKey);

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _userKey),
    ]);
  }
}
