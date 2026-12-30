import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/home_care_booking_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createWidgetUnderTest({ApiClient? apiClient}) {
    return MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomeCareBookingScreen(
          patientId: 101,
          patientName: 'عبدالرحمن الشهري',
          patientPhone: '0551234567',
          patientMrn: 'MRN-9021',
          apiClient: apiClient,
        ),
      ),
    );
  }

  group('HomeCareBookingScreen UI & Overflow Tests', () {
    testWidgets('Renders all 3 wizard steps and key sections cleanly', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Step 0
      expect(find.text('الخدمة الطبية المطلوبة:'), findsOneWidget);
      expect(find.text('من يحتاج الرعاية الطبية؟ (الملف العائلي):'), findsOneWidget);
      expect(find.text('إضافة فرد عائلة'), findsOneWidget);

      // Move to Step 1
      await tester.tap(find.textContaining('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('موقع المنزل (العناوين المحفوظة):'), findsOneWidget);
      expect(find.textContaining('العنوان الوطني المختصر'), findsOneWidget);
      expect(find.textContaining('منع التصوير داخل المنزل'), findsOneWidget);

      // Move to Step 2
      await tester.tap(find.textContaining('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('Apple Pay / مدى'), findsOneWidget);
      expect(find.text('محفظة العائلة'), findsOneWidget);
      expect(find.text('مواطن سعودي (0% طبية مؤهلة)'), findsOneWidget);
      expect(find.text('كود الخصم / الحملة (مثال: ENAYA15)'), findsOneWidget);
      expect(find.textContaining('تأكيد ودفع'), findsOneWidget);
    });

    testWidgets('Does not overflow on small screen (320px) with 1.5 textScale', (tester) async {
      FlutterErrorDetails? caughtDetails;
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        caughtDetails = details;
      };

      tester.view.physicalSize = const Size(320 * 2, 700 * 2);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 700),
            textScaler: TextScaler.linear(1.5),
          ),
          child: createWidgetUnderTest(),
        ),
      );
      await tester.pumpAndSettle();

      FlutterError.onError = originalOnError;
      expect(caughtDetails, isNull);

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    });

    testWidgets('Selecting family wallet displays shared billing info box', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('التالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('التالي'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('محفظة العائلة'));
      await tester.pumpAndSettle();

      expect(find.text('الدفع عبر محفظة العائلة المشتركة:'), findsOneWidget);
    });

    testWidgets('Tapping confirm booking without saved address prompts to pick address', (tester) async {
      final mockApi = ApiClient(
        client: MockClient((req) async => http.Response(
              jsonEncode({'ok': true, 'visit_number': 'HC-2026-9999'}),
              201,
              headers: {'content-type': 'application/json; charset=utf-8'},
            )),
      );
      await tester.pumpWidget(createWidgetUnderTest(apiClient: mockApi));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('التالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('التالي'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('تأكيد ودفع'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text('يرجى تحديد موقع المنزل أو إضافة عنوان تفصيلي أولاً.'),
        findsOneWidget,
      );
    });
  });
}
