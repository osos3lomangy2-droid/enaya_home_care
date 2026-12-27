import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_endpoints.dart';
import '../network/session_token_store.dart';

/// Offline-First Sync Queue for field clinicians and staff transport drivers.
/// Stores vitals, OTP check-ins, and shuttle updates locally when network drops,
/// then flushes them to Odoo (:8079) as soon as connectivity returns.
class OfflineSyncQueue {
  static const String _storageKey = 'alalameya_offline_sync_queue_v1';

  static Future<void> enqueue(Map<String, dynamic> event) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? <String>[];
    final payload = {
      ...event,
      'queued_at': DateTime.now().toIso8601String(),
    };
    raw.add(jsonEncode(payload));
    await prefs.setStringList(_storageKey, raw);
  }

  static Future<int> pendingCount() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_storageKey) ?? <String>[]).length;
  }

  static Future<int> flushToOdoo({String? apiKey, String? bearerToken}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? <String>[];
    if (raw.isEmpty) return 0;

    final events = raw.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    final headers = await SessionTokenStore.authHeaders();
    if (bearerToken != null && bearerToken.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${bearerToken.trim()}';
    } else if (apiKey != null && apiKey.trim().isNotEmpty) {
      headers.remove('Authorization');
      headers['X-Api-Key'] = apiKey.trim();
    }
    try {
      final res = await http
          .post(
            Uri.parse(ApiEndpoints.homeCareOfflineSyncBatch),
            headers: headers,
            body: jsonEncode({'events': events}),
          )
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded['ok'] == false) {
          return 0;
        }
        await prefs.remove(_storageKey);
        return (decoded is Map && decoded['synced_count'] is int)
            ? decoded['synced_count'] as int
            : events.length;
      }
    } catch (_) {
      // Keep items queued until next online sync
    }
    return 0;
  }
}
