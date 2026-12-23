import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../models/booking_model.dart';

/// REST API service for Tailor Booking CRUD operations against Express + MongoDB.
class BookingApiService {
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  Future<List<BookingModel>> getBookings() async {
    final response = await http.get(
      Uri.parse(ApiConstants.bookings),
      headers: _headers,
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && body['success'] == true) {
      final list = (body['data'] as List<dynamic>? ?? []);
      return list
          .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(body['message'] ?? 'Failed to load bookings.');
  }

  Future<BookingModel> getBookingById(String id) async {
    final response = await http.get(
      Uri.parse(ApiConstants.bookingById(id)),
      headers: _headers,
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && body['success'] == true) {
      return BookingModel.fromJson(body['data'] as Map<String, dynamic>);
    }
    throw Exception(body['message'] ?? 'Failed to load booking details.');
  }

  Future<BookingModel> createBooking(BookingModel booking) async {
    final response = await http.post(
      Uri.parse(ApiConstants.bookings),
      headers: _headers,
      body: jsonEncode(booking.toJson()),
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 201 && body['success'] == true) {
      return BookingModel.fromJson(body['data'] as Map<String, dynamic>);
    }
    throw Exception(body['message'] ?? 'Failed to create booking.');
  }

  Future<BookingModel> updateBooking(String id, BookingModel booking) async {
    final response = await http.put(
      Uri.parse(ApiConstants.bookingById(id)),
      headers: _headers,
      body: jsonEncode(booking.toJson()),
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && body['success'] == true) {
      return BookingModel.fromJson(body['data'] as Map<String, dynamic>);
    }
    throw Exception(body['message'] ?? 'Failed to update booking.');
  }

  Future<void> deleteBooking(String id) async {
    final response = await http.delete(
      Uri.parse(ApiConstants.bookingById(id)),
      headers: _headers,
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || body['success'] != true) {
      throw Exception(body['message'] ?? 'Failed to delete booking.');
    }
  }
}
