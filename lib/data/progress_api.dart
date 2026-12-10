import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/learner_progress.dart';
import 'api_config.dart';
import 'auth_session.dart';

class ProgressApi {
  static Future<LearnerProgress?> load(String courseKey) async {
    final request = await _authorizedRequest(courseKey);
    if (request == null) return null;
    try {
      final response = await http.get(
        request.uri,
        headers: {'Authorization': 'Bearer ${request.token}'},
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return null;
      return LearnerProgress.fromJson(jsonDecode(response.body));
    } catch (_) {
      return null;
    }
  }

  static Future<bool> save(
    String courseKey,
    LearnerProgress progress,
  ) async {
    final request = await _authorizedRequest(courseKey);
    if (request == null) return false;
    try {
      final response = await http
          .put(
            request.uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${request.token}',
            },
            body: jsonEncode(progress.toJson()),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<({Uri uri, String token})?> _authorizedRequest(
    String courseKey,
  ) async {
    final token = AuthSession.accessToken;
    if (token == null) return null;
    try {
      return (
        uri: ApiConfig.uri('/api/progress/$courseKey'),
        token: token,
      );
    } catch (_) {
      return null;
    }
  }
}
