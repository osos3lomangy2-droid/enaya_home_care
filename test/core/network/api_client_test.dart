import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/core/network/session_token_store.dart';

void main() {
  setUp(() async {
    await SessionTokenStore.clearToken();
  });

  test('attaches Bearer token and X-Request-Id header on GET', () async {
    await SessionTokenStore.saveToken('tok-abc');
    http.Request? captured;

    final mockClient = MockClient((req) async {
      captured = req;
      return http.Response(jsonEncode({'ok': true, 'count': 3}), 200);
    });

    final api = ApiClient(client: mockClient);
    final res = await api.getJson('http://127.0.0.1:8079/api/homecare/ping');

    expect(res['ok'], true);
    expect(res['count'], 3);
    expect(captured?.headers['Authorization'], 'Bearer tok-abc');
    expect(captured?.headers['X-Request-Id'], startsWith('ahc-'));
  });

  test('retries transient GET failure once and succeeds', () async {
    int attempts = 0;
    final mockClient = MockClient((req) async {
      attempts++;
      if (attempts == 1) {
        throw Exception('transient socket drop');
      }
      return http.Response(jsonEncode({'ok': true}), 200);
    });

    final api = ApiClient(client: mockClient);
    final res = await api.getJson('http://127.0.0.1:8079/api/homecare/ping');
    expect(attempts, 2);
    expect(res['ok'], true);
  });

  test('maps server error JSON cleanly to ApiException without retry on POST', () async {
    int attempts = 0;
    final mockClient = MockClient((req) async {
      attempts++;
      return http.Response(
        jsonEncode({'ok': false, 'error': 'هذه الخدمة غير متاحة حالياً'}),
        400,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final api = ApiClient(client: mockClient);
    await expectLater(
      () => api.postJson('http://127.0.0.1:8079/api/homecare/bookings', body: {'x': 1}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', 'هذه الخدمة غير متاحة حالياً'),
      ),
    );
    expect(attempts, 1);
  });
}
