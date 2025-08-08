import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/booking_model.dart';

class BookingService {
  static const baseUrl = 'http://192.168.1.11:8080';

  static Future<BookingModel> createBooking(Map<String, dynamic> data, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return BookingModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal membuat booking');
    }
  }

  static Future<List<BookingModel>> fetchMyBookings(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bookings'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data booking');
    }
  }

  static Future<void> cancelBooking(int id, String token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/bookings/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal membatalkan booking');
    }
  }

  static Future<List<BookingModel>> fetchAllBookings(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bookings/all'), // pastikan endpoint ini tersedia
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat semua data booking');
    }
  }

  static Future<void> updateBookingStatus(int id, String status, String token) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/$id/status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({"status": status}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengubah status booking');
    }
  }

  static Future<void> deleteBooking(int bookingId, String token) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/bookings/$bookingId'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );

  if (response.statusCode != 200) {
    throw Exception('Gagal menghapus pemesanan');
  }
}

static Future<void> updateConfirmationCode(int bookingId, String code, String token) async {
  final response = await http.put(
    Uri.parse('$baseUrl/bookings/$bookingId/confirmation-code'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: json.encode({'confirmationCode': code}),
  );

  if (response.statusCode != 200) {
    throw Exception('Gagal mengirim kode konfirmasi');
  }
}


}
