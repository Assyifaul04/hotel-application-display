import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/room_model.dart';

class RoomService {
  static const baseUrl = 'http://192.168.1.11:8080';

  static Future<List<RoomModel>> fetchRooms([String? token]) async {
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };

    final response = await http.get(
      Uri.parse('$baseUrl/rooms'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((room) => RoomModel.fromJson(room)).toList();
    } else {
      print('Gagal ambil kamar. Status: ${response.statusCode}, Body: ${response.body}');
      throw Exception('Gagal mengambil data kamar');
    }
  }

  static Future<bool> createRoom({
    required String roomType,
    required double roomPrice,
    required File imageFile,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/rooms');
    final base64Image = base64Encode(imageFile.readAsBytesSync());

    final body = jsonEncode({
      "roomType": roomType,
      "roomPrice": roomPrice,
      "photo": "data:image/png;base64,$base64Image",
      "booked": false
    });

    final response = await http.post(
      uri,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: body,
    );

    print("Respon POST kamar: ${response.statusCode} - ${response.body}");
    return response.statusCode == 200 || response.statusCode == 201;
  }

  static Future<RoomModel?> getRoomById(int roomId, [String? token]) async {
    final headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };

    final response = await http.get(
      Uri.parse('$baseUrl/rooms/$roomId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return RoomModel.fromJson(json.decode(response.body));
    } else {
      print("Gagal ambil data kamar id $roomId: ${response.body}");
      return null;
    }
  }

  // 🔧 Tambahkan method updateRoom di bawah ini
  static Future<bool> updateRoom({
    required int roomId,
    required String roomType,
    required double roomPrice,
    File? imageFile,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/rooms/$roomId');

    // Siapkan map body
    final Map<String, dynamic> body = {
      "roomType": roomType,
      "roomPrice": roomPrice,
      "booked": false, // opsional: tergantung backend
    };

    // Jika user memilih gambar baru, encode base64 dan tambahkan ke body
    if (imageFile != null) {
      final base64Image = base64Encode(imageFile.readAsBytesSync());
      body["photo"] = "data:image/png;base64,$base64Image";
    }

    final response = await http.put(
      uri,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    print("Respon PUT kamar: ${response.statusCode} - ${response.body}");
    return response.statusCode == 200;
  }

  static Future<bool> deleteRoom({
  required int roomId,
  required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/rooms/$roomId');
    print("Token yang digunakan: $token");
    

    final response = await http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

      print("Menghapus ke URL: $uri");
      print("Status code: ${response.statusCode}");
      print("Response body: ${response.body}");

    print("Respon DELETE kamar: ${response.statusCode} - ${response.body}");
    return response.statusCode == 200;
  }

  //   static Future<bool> deleteRoom({
  //   required int roomId,``
  //   required String token,
  //   }) async {
  //   final uri = Uri.parse('$baseUrl/rooms/$roomId');

  //   final response = await http.delete(
  //     uri,
  //     headers: {
  //       'Authorization': 'Bearer $token',
  //       'Content-Type': 'application/json', // tambahkan ini
  //     },
  //   );

  //   print("Status code: ${response.statusCode}");
  //   print("Response body: ${response.body}");

  //   return response.statusCode == 200 || response.statusCode == 204;
  // }

}
