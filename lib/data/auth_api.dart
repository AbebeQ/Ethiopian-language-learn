import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';
import 'api_config.dart';
import 'auth_session.dart';

class AuthApi {
  static Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String? legacyClaimCode,
  }) async {
    return _authenticate('/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      if (legacyClaimCode != null && legacyClaimCode.isNotEmpty)
        'legacyClaimCode': legacyClaimCode,
    });
  }

  static Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    return _authenticate('/api/auth/login', {
      'email': email,
      'password': password,
    });
  }

  static Future<AppUser> _authenticate(
    String path,
    Map<String, String> body,
  ) async {
    final response = await http
        .post(
          ApiConfig.uri(path),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data['message'];
      throw Exception(message is String ? message : 'Authentication failed');
    }
    final user = AppUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
    await AuthSession.save(data['token'].toString(), user);
    return user;
  }
}