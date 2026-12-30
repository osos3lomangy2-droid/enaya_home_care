import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enaya_home_care/core/network/session_token_store.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SessionTokenStore.clearSession();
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

  test('saves, restores, and clears full user session (token + userJson)', () async {
    expect(await SessionTokenStore.getSavedUserSession(), isNull);

    final userPayload = <String, dynamic>{
      'id': 42,
      'name': 'خالد العتيبي',
      'phone': '0551234567',
      'role': 'patient',
      'mrn': 'MRN-2026-0042',
    };

    await SessionTokenStore.saveToken('jwt.token.value');
    await SessionTokenStore.saveUserSession(userPayload);

    final restored = await SessionTokenStore.getSavedUserSession();
    expect(restored, isNotNull);
    expect(restored!['id'], 42);
    expect(restored['name'], 'خالد العتيبي');
    expect(restored['role'], 'patient');
    expect(restored['mrn'], 'MRN-2026-0042');
    expect(await SessionTokenStore.getToken(), 'jwt.token.value');

    await SessionTokenStore.clearSession();
    expect(await SessionTokenStore.getToken(), isNull);
    expect(await SessionTokenStore.getSavedUserSession(), isNull);
  });
}
