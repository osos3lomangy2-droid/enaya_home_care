import 'package:shared_preferences/shared_preferences.dart';

/// Stores and provides the signed mobile Bearer token using SharedPreferences
/// with an in-memory fallback for test environments.
class SessionTokenStore {
  static const String _tokenKey = 'auth_bearer_token';
  static String? _cachedToken;

  static Future<void> saveToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    _cachedToken = trimmed;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(milliseconds: 300));
      await prefs.setString(_tokenKey, trimmed);
    } catch (_) {
      // Safe fallback in unit/widget tests without platform channels
    }
  }

  static Future<String?> getToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken;
    }
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(milliseconds: 300));
      _cachedToken = prefs.getString(_tokenKey);
      return _cachedToken;
    } catch (_) {
      return _cachedToken;
    }
  }

  static Future<void> clearToken() async {
    _cachedToken = null;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(milliseconds: 300));
      await prefs.remove(_tokenKey);
    } catch (_) {
      // Safe fallback
    }
  }

  static Future<Map<String, String>> authHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}

