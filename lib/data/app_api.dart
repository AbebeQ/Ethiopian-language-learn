import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_session.dart';

class AppApi {
  static Map<String, String> get imageHeaders {
    final token = AuthSession.accessToken;
    return token == null ? {} : {'Authorization': 'Bearer $token'};
  }

  static Future<Map<String, dynamic>?> getProfile() async {
    final response = await _request('GET', '/api/users/me');
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body);
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  static Future<bool> saveProfile(Map<String, dynamic> profile) async {
    final response = await _request(
      'PUT',
      '/api/users/me',
      body: {'profile': profile},
    );
    return response.statusCode == 200;
  }

  static Future<bool> setPresence(bool online) async {
    final response = await _request(
      'PATCH',
      '/api/users/me/presence',
      body: {'online': online},
    );
    return response.statusCode == 200;
  }

  static Future<String?> uploadAvatar(String data, String contentType) async {
    final response = await _request(
      'PUT',
      '/api/users/me/avatar',
      body: {'data': data, 'contentType': contentType},
    );
    if (response.statusCode != 200) return null;
    return (jsonDecode(response.body) as Map<String, dynamic>)['avatarUrl']
        ?.toString();
  }

    static String publicUrl(String url) =>
      url.startsWith('http') ? url : '${ApiConfig.baseUrl}$url';

  static Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final response = await _request('GET', '/api/users/leaderboard');
    if (response.statusCode != 200) return [];
    final data = jsonDecode(response.body);
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<Map<String, dynamic>?> getContent(String key) async {
    final response = await _request('GET', '/api/content/${Uri.encodeComponent(key)}');
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body);
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  static Stream<List<Map<String, dynamic>>> watchMessages(String recipient) {
    return Stream.periodic(const Duration(seconds: 3))
        .asyncMap((_) => getMessages(recipient));
  }

  static Future<List<Map<String, dynamic>>> getMessages(String recipient) async {
    final response = await _request(
      'GET',
      '/api/chats/${Uri.encodeComponent(recipient)}/messages',
    );
    if (response.statusCode != 200) return [];
    final data = jsonDecode(response.body);
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<bool> sendMessage(String recipient, String message) async {
    final response = await _request(
      'POST',
      '/api/chats/messages',
      body: {'recipient': recipient, 'message': message},
    );
    return response.statusCode == 201;
  }

  static Future<http.Response> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = AuthSession.accessToken;
    if (token == null) throw StateError('Could not get an access token');
    final headers = {
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };
    final uri = ApiConfig.uri(path);
    final encodedBody = body == null ? null : jsonEncode(body);
    return switch (method) {
      'GET' => http.get(uri, headers: headers).timeout(const Duration(seconds: 8)),
      'PUT' => http.put(uri, headers: headers, body: encodedBody).timeout(const Duration(seconds: 8)),
      'PATCH' => http.patch(uri, headers: headers, body: encodedBody).timeout(const Duration(seconds: 8)),
      'POST' => http.post(uri, headers: headers, body: encodedBody).timeout(const Duration(seconds: 8)),
      _ => throw ArgumentError.value(method, 'method'),
    };
  }
}