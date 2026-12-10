import 'package:flutter/foundation.dart';

class ApiConfig {
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl.replaceFirst(RegExp(r'/$'), '');
    }
    if (kIsWeb) return 'http://localhost:3001';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:3001',
      _ => 'http://localhost:3001',
    };
  }

  static Uri uri(String path) => Uri.parse('$baseUrl$path');
}
