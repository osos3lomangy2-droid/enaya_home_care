import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores and provides the signed mobile Bearer token and persisted user session
/// using SharedPreferences with an in-memory fallback for test environments.
class SessionTokenStore {
  static const String _tokenKey = 'auth_bearer_token';
  static const String _userSessionKey = 'auth_user_session_json';
  static String? _cachedToken;
  static Map<String, dynamic>? _cachedUserSession;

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

  static Future<void> saveUserSession(Map<String, dynamic> userJson) async {
    if (userJson.isEmpty) return;
    final copy = Map<String, dynamic>.from(userJson);
    _cachedUserSession = copy;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(milliseconds: 300));
      await prefs.setString(_userSessionKey, jsonEncode(copy));
    } catch (_) {
      // Safe fallback in unit/widget tests without platform channels
    }
  }

  static Future<Map<String, dynamic>?> getSavedUserSession() async {
    if (_cachedUserSession != null && _cachedUserSession!.isNotEmpty) {
      return Map<String, dynamic>.from(_cachedUserSession!);
    }
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(milliseconds: 300));
      final raw = prefs.getString(_userSessionKey);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _cachedUserSession = Map<String, dynamic>.from(decoded);
        return Map<String, dynamic>.from(decoded);
      }
      if (decoded is Map) {
        final mapped = Map<String, dynamic>.from(decoded);
        _cachedUserSession = mapped;
        return Map<String, dynamic>.from(mapped);
      }
      return null;
    } catch (_) {
      return _cachedUserSession != null
          ? Map<String, dynamic>.from(_cachedUserSession!)
          : null;
    }
  }

  static Future<void> clearSession() async {
    _cachedToken = null;
    _cachedUserSession = null;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(milliseconds: 300));
      await prefs.remove(_tokenKey);
      await prefs.remove(_userSessionKey);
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

