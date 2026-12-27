import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/features/home_care/data/booking_preferences_store.dart';
import 'package:enaya_home_care/features/home_care/data/home_care_catalog_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HomeCareCatalogService', () {
    test('caches catalog within TTL and deduplicates requests', () async {
      int calls = 0;
      DateTime fakeNow = DateTime(2026, 12, 21, 10, 0, 0);

      final mockClient = MockClient((req) async {
        calls++;
        return http.Response(
          jsonEncode({
            'services': [
              {'id': 1, 'name': 'متابعة مجانية', 'category': 'nursing', 'price': 0},
              {'id': 2, 'name': 'تغيير ضماد', 'category': 'nursing', 'price': 150},
              {'id': 3, 'name': 'جلسة علاج طبيعي', 'category': 'physio', 'price': 350},
            ],
            'packages': [
              {'id': 10, 'name': 'باقة 6 جلسات علاج طبيعي', 'price': 1800},
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = HomeCareCatalogService(
        apiClient: ApiClient(client: mockClient),
        ttl: const Duration(minutes: 10),
        now: () => fakeNow,
      );

      // Concurrent calls share one network request
      final results = await Future.wait([
        service.getCatalog(),
        service.getCatalog(),
      ]);
      expect(calls, 1);
      expect(results.first.services.length, 3);
      expect(results.first.packages.length, 1);

      // Paid services come before free services
      final nursing = results.first.servicesForCategory('nursing');
      expect(nursing.first['name'], 'تغيير ضماد');
      expect(nursing.last['name'], 'متابعة مجانية');

      // Within TTL: still cached
      fakeNow = fakeNow.add(const Duration(minutes: 5));
      await service.getCatalog();
      expect(calls, 1);

      // Past TTL: refetches
      fakeNow = fakeNow.add(const Duration(minutes: 6));
      await service.getCatalog();
      expect(calls, 2);

      // Force refresh bypasses cache
      await service.getCatalog(forceRefresh: true);
      expect(calls, 3);
    });
  });

  group('BookingPreferencesStore', () {
    test('persists and restores city, idType, address, and payment method', () async {
      final initial = await BookingPreferencesStore.load();
      expect(initial.cityKey, 'riyadh');
      expect(initial.idType, 'citizen');

      await BookingPreferencesStore.save(
        cityKey: 'jeddah',
        idType: 'resident',
        address: 'حي الشاطئ، شارع الأمير فيصل',
        paymentMethod: 'cash',
      );

      final loaded = await BookingPreferencesStore.load();
      expect(loaded.cityKey, 'jeddah');
      expect(loaded.idType, 'resident');
      expect(loaded.address, 'حي الشاطئ، شارع الأمير فيصل');
      expect(loaded.paymentMethod, 'cash');
    });
  });
}
