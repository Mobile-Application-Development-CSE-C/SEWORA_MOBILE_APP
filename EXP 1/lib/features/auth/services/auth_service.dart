import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/user_model.dart';

/// User-friendly exception for authentication and network errors.
class AuthException implements Exception {
  const AuthException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Communicates with the shared SEWORA Node.js + Express authentication API.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final body = await _postJson(ApiConstants.login, {
      'email': email.trim(),
      'password': password,
    });

    final token = body['token']?.toString() ?? '';
    final userMap = body['user'] as Map<String, dynamic>?;
    if (token.isEmpty || userMap == null) {
      throw const AuthException('Invalid response received from server.');
    }

    return AuthResponse(
      token: token,
      user: UserModel.fromJson(userMap),
      message: body['message']?.toString() ?? 'Login successful.',
    );
  }

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required UserRole role,
    required bool acceptedTerms,
  }) async {
    final body = await _postJson(ApiConstants.register, {
      'fullName': fullName.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
      'confirmPassword': confirmPassword,
      'role': role.value,
      'acceptedTerms': acceptedTerms,
    });

    final token = body['token']?.toString() ?? '';
    final userMap = body['user'] as Map<String, dynamic>?;
    if (token.isEmpty || userMap == null) {
      throw const AuthException('Invalid response received from server.');
    }

    return AuthResponse(
      token: token,
      user: UserModel.fromJson(userMap),
      message: body['message']?.toString() ?? 'Account created successfully.',
    );
  }

  Future<bool> isEmailAvailable(String email) async {
    try {
      final uri = Uri.parse(ApiConstants.checkEmail).replace(
        queryParameters: {'email': email.trim()},
      );
      final response = await _client
          .get(uri, headers: _jsonHeaders)
          .timeout(_timeout);
      final decoded = _decodeBody(response);
      if (response.statusCode == 200) {
        return decoded['available'] == true;
      }
      return true;
    } catch (_) {
      // Do not block typing/submission if the availability pre-check fails.
      return true;
    }
  }

  Future<String> forgotPassword({required String email}) async {
    final body = await _postJson(ApiConstants.forgotPassword, {
      'email': email.trim(),
    });
    return body['message']?.toString() ??
        'If an account exists, a password reset link has been sent.';
  }

  Future<String> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final body = await _postJson(ApiConstants.resetPassword, {
      'token': token.trim(),
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    });
    return body['message']?.toString() ?? 'Password reset successful.';
  }

  Future<Map<String, dynamic>> _postJson(
    String url,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: _jsonHeaders,
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      final decoded = _decodeBody(response);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final serverMessage = decoded['message']?.toString();
      throw AuthException(
        serverMessage?.isNotEmpty == true
            ? serverMessage!
            : _fallbackMessageForStatus(response.statusCode),
        statusCode: response.statusCode,
      );
    } on AuthException {
      rethrow;
    } on SocketException {
      throw const AuthException(
        'Unable to connect to the SEWORA server. Check your internet or server status.',
      );
    } on TimeoutException {
      throw const AuthException(
        'Request timed out. Please try again in a moment.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Network connection error. Please ensure the backend server is reachable.',
      );
    } catch (_) {
      throw const AuthException(
        'An unexpected error occurred. Please try again.',
      );
    }
  }

  Map<String, dynamic> _decodeBody(http.Response response) {
    if (response.body.isEmpty) return {};
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is Map<String, dynamic>) return parsed;
      return {};
    } catch (_) {
      return {};
    }
  }

  String _fallbackMessageForStatus(int statusCode) {
    if (statusCode == 401) return 'Invalid email or password.';
    if (statusCode == 404) return 'Account not found.';
    if (statusCode == 409) return 'An account with this email already exists.';
    if (statusCode >= 500) {
      return 'Server error. Please try again later.';
    }
    return 'Request could not be completed. Please check your input.';
  }
}
