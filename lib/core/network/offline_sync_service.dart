import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_endpoints.dart';
import 'session_token_store.dart';

/// Offline JSON cache and pending-write sync queue for home care visits,
/// plus PDPL-compliant zero-PHI push channel registration.
class OfflineSyncService {
  static const String _cachePrefix = 'enaya_offline_cache_';
  static const String _queueKey = 'enaya_pending_sync_queue';
  static final Map<String, String> _memoryCache = {};
  static final List<Map<String, dynamic>> _memoryQueue = [];

  static Future<void> cacheData(String key, Map<String, dynamic> jsonMap) async {
    final encoded = jsonEncode(jsonMap);
    _memoryCache[key] = encoded;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_cachePrefix$key', encoded);
    } catch (_) {
      // Safe fallback
    }
  }

  static Future<Map<String, dynamic>?> getCachedData(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_cachePrefix$key') ?? _memoryCache[key];
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      final raw = _memoryCache[key];
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    }
  }

  static Future<void> enqueuePendingSync(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final item = <String, dynamic>{
      'endpoint': endpoint,
      'body': body,
      'queued_at': DateTime.now().toIso8601String(),
    };
    _memoryQueue.add(item);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_queueKey);
      final List<dynamic> list = raw != null && raw.isNotEmpty ? jsonDecode(raw) : [];
      list.add(item);
      await prefs.setString(_queueKey, jsonEncode(list));
    } catch (_) {
      // Safe fallback
    }
  }

  static Future<int> flushPendingSync(http.Client client) async {
    List<dynamic> queue = [];
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_queueKey);
      if (raw != null && raw.isNotEmpty) {
        queue = jsonDecode(raw);
      } else if (_memoryQueue.isNotEmpty) {
        queue = List<dynamic>.from(_memoryQueue);
      }
    } catch (_) {
      queue = List<dynamic>.from(_memoryQueue);
    }

    if (queue.isEmpty) return 0;

    final headers = await SessionTokenStore.authHeaders();
    final remaining = <dynamic>[];
    int syncedCount = 0;

    for (final entry in queue) {
      if (entry is! Map<String, dynamic>) continue;
      final endpoint = entry['endpoint']?.toString() ?? '';
      final body = entry['body'];
      if (endpoint.isEmpty) continue;

      final uri = endpoint.startsWith('http')
          ? Uri.parse(endpoint)
          : Uri.parse('${ApiEndpoints.baseUrl}$endpoint');
      try {
        final res = await client.post(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        );
        if (res.statusCode >= 200 && res.statusCode < 300) {
          syncedCount++;
        } else {
          remaining.add(entry);
        }
      } catch (_) {
        remaining.add(entry);
      }
    }

    _memoryQueue
      ..clear()
      ..addAll(remaining.whereType<Map<String, dynamic>>());

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_queueKey, jsonEncode(remaining));
    } catch (_) {
      // Safe fallback
    }
    return syncedCount;
  }

  static Future<bool> registerPushChannel(
    http.Client client,
    int patientId,
    String channelToken,
  ) async {
    try {
      final headers = await SessionTokenStore.authHeaders();
      final response = await client.post(
        Uri.parse(ApiEndpoints.registerPushDevice),
        headers: headers,
        body: jsonEncode({
          'patient_id': patientId,
          'push_channel_token': channelToken,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['status'] == 'success';
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

