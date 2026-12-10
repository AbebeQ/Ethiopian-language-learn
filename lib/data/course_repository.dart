import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/language_lesson.dart';
import 'api_config.dart';

class CourseRepository {
  static Future<List<LanguageLesson>> loadLessons({String? level}) async {
    try {
      final levelQuery = level == null ? '' : '?level=$level';
      final response = await http
          .get(ApiConfig.uri('/api/lessons$levelQuery'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded
              .map((lesson) => LanguageLesson.fromJson(
                    Map<String, dynamic>.from(lesson as Map),
                  ))
              .toList();
        }
      }
    } catch (_) {
      // The bundled catalog keeps lessons available when the API is offline.
    }
    final source =
        await rootBundle.loadString('assets/lesson_data/lessons.json');
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final lessons = decoded['lessons'] as List<dynamic>;
    return lessons
        .map(
            (lesson) => LanguageLesson.fromJson(lesson as Map<String, dynamic>))
        .toList();
  }
}
