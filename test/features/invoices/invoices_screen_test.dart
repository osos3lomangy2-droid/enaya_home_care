import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/features/invoices/presentation/views/invoices_screen.dart';

void main() {
  setUp(() async {
    await initDependencyInjection();
    sl.unregister<http.Client>();
    sl.registerLazySingleton<http.Client>(() => MockClient((req) async {
          if (req.url.path.contains('invoices/pay')) {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'status': 'success',
                'message': 'تم سداد الفاتورة بنجاح',
                'receipt': {
                  'invoice_id': body['invoice_id'],
                  'invoice_name': body['invoice_name'],
                  'amount': body['amount'],
                  'payment_method': body['payment_method'],
                  'payment_date': '2026-12-26 15:00',
                  'transaction_reference': 'TXN-MADA-202691',
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'invoices': [
                {
                  'id': 801,
                  'name': 'INV/2026/00801',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'date': '2026-11-26',
                  'service_type': 'consultation',
                  'service_type_label': 'كشف طبي',
                  'total_amount': 345.0,
                  'tax_amount': 45.0,
                  'insurance_covered_amount': 245.0,
                  'patient_share_amount': 100.0,
                  'payment_state': 'unpaid',
                  'payment_state_label': 'غير مسددة',
                  'lines': [],
                },
                {
                  'id': 802,
                  'name': 'INV/2026/00794',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'date': '2026-11-24',
                  'service_type': 'lab',
                  'service_type_label': 'تحاليل مخبرية',
                  'total_amount': 460.0,
                  'tax_amount': 60.0,
                  'insurance_covered_amount': 320.0,
                  'patient_share_amount': 140.0,
                  'payment_state': 'unpaid',
                  'payment_state_label': 'غير مسددة',
                  'lines': [],
                },
                {
                  'id': 803,
                  'name': 'INV/2026/00750',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'date': '2026-11-15',
                  'service_type': 'home_care',
                  'service_type_label': 'رعاية منزلية',
                  'total_amount': 287.5,
                  'tax_amount': 37.5,
                  'insurance_covered_amount': 137.5,
                  'patient_share_amount': 150.0,
                  'payment_state': 'paid',
                  'payment_state_label': 'مسددة بالكامل',
                  'payment_method': 'mada',
                  'payment_method_label': 'مدى',
                  'payment_date': '2026-11-15 14:20',
                  'transaction_reference': 'TXN-MADA-904182',
                  'lines': [],
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }));
  });

  tearDown(() async {
    await sl.reset();
  });

  group('InvoicesScreen Widget Tests', () {
    testWidgets('Displays patient header, summary card, and invoice cards cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: InvoicesScreen(
              patientId: 101,
              patientName: 'عبدالرحمن الشهري',
              patientMrn: 'MRN-2026-9021',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
      expect(find.text('MRN-2026-9021'), findsOneWidget);
      expect(find.text('240.00 ر.س'), findsOneWidget);
      expect(find.text('INV/2026/00801'), findsOneWidget);
      expect(find.text('INV/2026/00794'), findsOneWidget);
      expect(find.text('INV/2026/00750'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Filters invoices between unpaid and paid', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: InvoicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('غير مسددة').first);
      await tester.pumpAndSettle();
      expect(find.text('INV/2026/00801'), findsOneWidget);
      expect(find.text('INV/2026/00794'), findsOneWidget);
      expect(find.text('INV/2026/00750'), findsNothing);

      await tester.tap(find.text('مسددة').first);
      await tester.pumpAndSettle();
      expect(find.text('INV/2026/00750'), findsOneWidget);
      expect(find.text('INV/2026/00801'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Opens payment sheet, confirms payment, and displays certified receipt', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: InvoicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final payBtn = find.text('سداد فوري');
      expect(payBtn, findsOneWidget);
      await tester.tap(payBtn);
      await tester.pumpAndSettle();

      expect(find.text('سداد الفاتورة INV/2026/00801'), findsOneWidget);
      await tester.tap(find.text('Apple Pay'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تأكيد الدفع الإلكتروني'));
      await tester.pumpAndSettle();

      expect(find.text('إيصال سداد إلكتروني معتمد'), findsOneWidget);
      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();

      // Remaining unpaid drops from 240.00 to 140.00
      expect(find.text('140.00 ر.س'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Zero overflow on small screen (320x640) with 1.5 textScale', (tester) async {
      tester.view.physicalSize = const Size(320 * 2.0, 640 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: InvoicesScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

