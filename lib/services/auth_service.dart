// lib/services/auth_service.dart
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String baseUrl = "http://192.168.1.11:8080"; // Ganti sesuai IP backend kamu

  Future<String?> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

  print("Login response body: ${response.body}");

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final token = data["token"];
    final roles = data["roles"];
    final name = data["name"]; // Ambil nama

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);

    if (roles != null && roles.isNotEmpty) {
      await prefs.setString("role", roles[0]);
    } else {
      await prefs.setString("role", "GUEST");
    }

    if (name != null) {
      await prefs.setString("userName", name);
    }
    return token;
  }
  else {
        return null;
      }
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }


  Future<String?> register(String name, String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/register-user');

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return "Registration success";
    } else {
      return "Registration failed: ${response.body}";
    }
  }
}
