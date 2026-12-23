import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../auth/services/secure_storage_service.dart';
import '../models/tailor_dashboard_models.dart';

/// Exception thrown by [TailorApiService] for HTTP or network failures.
class TailorApiException implements Exception {
  const TailorApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Result returned when sending a quotation to a customer.
class QuotationResult {
  const QuotationResult({
    required this.order,
    required this.message,
    this.workloadWarning,
  });

  final TailorOrderModel order;
  final String message;
  final String? workloadWarning;
}

/// Communicates with the SEWORA Node.js + MongoDB Tailor API endpoints.
class TailorApiService {
  TailorApiService({
    http.Client? client,
    SecureStorageService? storage,
  })  : _client = client ?? http.Client(),
        _storage = storage ?? SecureStorageService();

  final http.Client _client;
  final SecureStorageService _storage;
  static const Duration _timeout = Duration(seconds: 15);

  Future<Map<String, String>> _authHeaders() async {
    final token = await _storage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<TailorDashboardOverview> fetchDashboard() async {
    final data = await _request('GET', ApiConstants.tailorDashboard);
    return TailorDashboardOverview.fromJson(data);
  }

  Future<TailorProfileModel> updateProfile(TailorProfileModel profile) async {
    final data = await _request(
      'PUT',
      ApiConstants.tailorProfile,
      body: profile.toUpdateJson(),
    );
    return TailorProfileModel.fromJson(
      data['profile'] as Map<String, dynamic>? ?? {},
    );
  }

  Future<List<TailorOrderModel>> seedSampleOrders() async {
    final data = await _request('POST', ApiConstants.tailorSeedOrders);
    final raw = data['orders'] as List? ?? [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(TailorOrderModel.fromJson)
        .toList();
  }

  Future<QuotationResult> sendQuotation({
    required String orderId,
    required double quotedPrice,
    required DateTime estimatedDeliveryDate,
    String additionalInstructions = '',
  }) async {
    final data = await _request(
      'POST',
      ApiConstants.tailorOrderQuote(orderId),
      body: {
        'quotedPrice': quotedPrice,
        'estimatedDeliveryDate': estimatedDeliveryDate.toIso8601String(),
        'additionalInstructions': additionalInstructions,
      },
    );
    return QuotationResult(
      order: TailorOrderModel.fromJson(
        data['order'] as Map<String, dynamic>? ?? {},
      ),
      message: (data['message'] ?? 'Quotation sent.').toString(),
      workloadWarning: data['workloadWarning']?.toString(),
    );
  }

  Future<TailorOrderModel> recordCustomerDecision({
    required String orderId,
    required String decision,
  }) async {
    final data = await _request(
      'POST',
      ApiConstants.tailorOrderDecision(orderId),
      body: {'decision': decision},
    );
    return TailorOrderModel.fromJson(
      data['order'] as Map<String, dynamic>? ?? {},
    );
  }

  Future<TailorOrderModel> rejectRequest(String orderId) async {
    final data = await _request('POST', ApiConstants.tailorOrderReject(orderId));
    return TailorOrderModel.fromJson(
      data['order'] as Map<String, dynamic>? ?? {},
    );
  }

  Future<TailorOrderModel> updateOrderStatus({
    required String orderId,
    required TailorOrderStatus status,
    double? amountReceived,
  }) async {
    final data = await _request(
      'PATCH',
      ApiConstants.tailorOrderStatus(orderId),
      body: {
        'status': status.apiValue,
        'amountReceived': ?amountReceived,
      },
    );
    return TailorOrderModel.fromJson(
      data['order'] as Map<String, dynamic>? ?? {},
    );
  }

  Future<List<TailorCustomerSummary>> fetchCustomers() async {
    final data = await _request('GET', ApiConstants.tailorCustomers);
    final raw = data['customers'] as List? ?? [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(TailorCustomerSummary.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String url, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _authHeaders();
      final uri = Uri.parse(url);
      final encoded = body != null ? jsonEncode(body) : null;

      late http.Response response;
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: encoded)
              .timeout(_timeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: encoded)
              .timeout(_timeout);
          break;
        case 'PATCH':
          response = await _client
              .patch(uri, headers: headers, body: encoded)
              .timeout(_timeout);
          break;
        default:
          throw TailorApiException('Unsupported HTTP method: $method');
      }

      final decoded = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      throw TailorApiException(
        decoded['message']?.toString() ??
            'Server returned status ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    } on TailorApiException {
      rethrow;
    } on SocketException {
      throw const TailorApiException(
        'Cannot reach SEWORA backend server. Ensure Node.js & MongoDB are running.',
      );
    } on TimeoutException {
      throw const TailorApiException(
        'Request timed out while contacting SEWORA backend.',
      );
    } on http.ClientException {
      throw const TailorApiException(
        'Network error while connecting to SEWORA backend.',
      );
    } catch (e) {
      throw TailorApiException('Unexpected error: $e');
    }
  }
}
