import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Emülatörden bilgisayardaki API'ye ulaşmak için 10.0.2.2 kullanılır.
const baseUrl = 'http://10.0.2.2:8000';
const _tokenKey = 'token';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}

Future<String?> readToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_tokenKey);
}

Future<void> login(String email, String password) async {
  final r = await http.post(
    Uri.parse('$baseUrl/auth/login'),
    body: {'username': email, 'password': password},
  );
  if (r.statusCode != 200) throw AuthException('Giriş başarısız');
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_tokenKey, jsonDecode(r.body)['access_token']);
}

Future<void> register(String name, String email, String password) async {
  final r = await http.post(
    Uri.parse('$baseUrl/auth/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'display_name': name,
      'email': email,
      'password': password,
    }),
  );
  if (r.statusCode != 201) throw AuthException('Kayıt başarısız');
  await login(email, password);
}

Future<Map<String, dynamic>?> me() async {
  final token = await readToken();
  if (token == null) return null;
  final r = await http.get(
    Uri.parse('$baseUrl/auth/me'),
    headers: {'Authorization': 'Bearer $token'},
  );
  if (r.statusCode == 200) {
    return jsonDecode(utf8.decode(r.bodyBytes));
  }
  await logout();
  return null;
}

Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_tokenKey);
}