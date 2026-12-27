import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enaya_home_care/core/network/session_token_store.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SessionTokenStore.clearToken();
  });

  test('saves, returns Authorization header, and clears bearer token', () async {
    final initialHeaders = await SessionTokenStore.authHeaders();
    expect(initialHeaders['Authorization'], isNull);

    await SessionTokenStore.saveToken('hdr.payload.sig');
    expect(await SessionTokenStore.getToken(), 'hdr.payload.sig');

    final authHeaders = await SessionTokenStore.authHeaders();
    expect(authHeaders['Authorization'], 'Bearer hdr.payload.sig');
    expect(authHeaders['Content-Type'], 'application/json');

    await SessionTokenStore.clearToken();
    expect(await SessionTokenStore.getToken(), isNull);
  });
}
