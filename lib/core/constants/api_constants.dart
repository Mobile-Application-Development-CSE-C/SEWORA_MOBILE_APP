import 'package:flutter/foundation.dart';

/// API endpoint configuration shared across Flutter platforms.
class ApiConstants {
  ApiConstants._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  static String get register => '$baseUrl/auth/register';
  static String get login => '$baseUrl/auth/login';
  static String get checkEmail => '$baseUrl/auth/check-email';
  static String get forgotPassword => '$baseUrl/auth/forgot-password';
  static String get resetPassword => '$baseUrl/auth/reset-password';
  static String get me => '$baseUrl/auth/me';

  // Tailor Dashboard & Workload Management endpoints
  static String get tailorDashboard => '$baseUrl/tailor/dashboard';
  static String get tailorProfile => '$baseUrl/tailor/profile';
  static String get tailorOrders => '$baseUrl/tailor/orders';
  static String get tailorSeedOrders => '$baseUrl/tailor/orders/seed-sample';
  static String tailorOrderQuote(String id) => '$baseUrl/tailor/orders/$id/quote';
  static String tailorOrderDecision(String id) =>
      '$baseUrl/tailor/orders/$id/customer-decision';
  static String tailorOrderReject(String id) => '$baseUrl/tailor/orders/$id/reject';
  static String tailorOrderStatus(String id) => '$baseUrl/tailor/orders/$id/status';
  static String get tailorWorkload => '$baseUrl/tailor/workload';
  static String get tailorCustomers => '$baseUrl/tailor/customers';
  static String get tailorEarnings => '$baseUrl/tailor/earnings';

  // EXP 3: Tailor Booking Management endpoints
  static String get bookings => '$baseUrl/bookings';
  static String bookingById(String id) => '$baseUrl/bookings/$id';
}
