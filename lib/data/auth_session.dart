import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/app_user.dart';

class AuthSession {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'api_access_token';
  static const _userKey = 'api_user';

  static String? accessToken;
  static AppUser? currentUser;

  static Future<AppUser?> restore() async {
    accessToken = await _storage.read(key: _tokenKey);
    final storedUser = await _storage.read(key: _userKey);
    if (accessToken == null || storedUser == null) {
      await clear();
      return null;
    }
    try {
      final payload = accessToken!.split('.')[1];
      final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(payload))),
      ) as Map<String, dynamic>;
      final expiresAt = claims['exp'];
      if (expiresAt is! num ||
          DateTime.now().millisecondsSinceEpoch ~/ 1000 >= expiresAt) {
        await clear();
        return null;
      }
    } catch (_) {
      await clear();
      return null;
    }
    currentUser = AppUser.fromJson(
      Map<String, dynamic>.from(jsonDecode(storedUser) as Map),
    );
    return currentUser;
  }

  static Future<void> save(String token, AppUser user) async {
    accessToken = token;
    currentUser = user;
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
  }

  static Future<void> clear() async {
    accessToken = null;
    currentUser = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}