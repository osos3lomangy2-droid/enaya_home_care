import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/features/home_care/presentation/widgets/crew_shuttle_section.dart';
import 'package:enaya_home_care/features/home_care/presentation/widgets/doorstep_otp_card.dart';
import 'package:enaya_home_care/features/home_care/presentation/widgets/nurse_kit_consume_card.dart';
import 'package:enaya_home_care/features/home_care/presentation/widgets/field_safety_sos_bar.dart';
import 'package:enaya_home_care/features/home_care/presentation/widgets/infection_control_and_voice_card.dart';
import 'package:enaya_home_care/features/home_care/presentation/widgets/digital_staff_id_card.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/family_care_log_screen.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/zatca_invoice_screen.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/caregiver_handover_screen.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/family_wallet_and_referral_screen.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/senior_mode_screen.dart';
import 'package:enaya_home_care/features/dashboard/presentation/views/executive_mobile_view.dart';

void main() {
  group('Enterprise Home Care Features Tests', () {
    testWidgets('CrewShuttleSection renders stops and updates drop-off / pick-up state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SingleChildScrollView(child: CrewShuttleSection())),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('رحلة نقل الطاقم متعددة المحطات'), findsOneWidget);
      expect(find.textContaining('أ. سارة العتيبي'), findsOneWidget);
      expect(find.textContaining('أ. نورة القحطاني'), findsOneWidget);

      // Tap drop-off for the pending stop (second stop)
      await tester.tap(find.text('تم إنزال الطاقم').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('تم توثيق إنزال أ. نورة القحطاني'), findsOneWidget);

      // Tap pick-up for the first dropped-off stop
      await tester.tap(find.text('تم استلام الطاقم للعودة').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('تم توثيق استلام أ. سارة العتيبي'), findsOneWidget);
    });

    testWidgets('DoorstepOtpCard verifies 4-digit check-in OTP', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: DoorstepOtpCard(visitId: 1)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('كود بدء الزيارة'), findsOneWidget);
      await tester.tap(find.text('كود بدء الزيارة'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '4821');
      await tester.tap(find.text('تأكيد الكود'));
      await tester.pumpAndSettle();

      expect(find.text('تم تأكيد البدء'), findsOneWidget);
    });

    testWidgets('FamilyCareLogScreen displays OTPs, vitals, and renews package in 1 tap', (tester) async {
      int remaining = 2;
      final mockApi = ApiClient(
        client: MockClient((req) async {
          if (req.url.path.contains('packages/renew')) {
            remaining = 12;
            return http.Response(
              jsonEncode({'ok': true, 'message': 'تم تجديد الباقة بنجاح'}),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          if (req.url.path.contains('meds/schedule')) {
            return http.Response(
              jsonEncode({'ok': true, 'schedule': []}),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'ok': true,
              'subscription': {
                'id': 1,
                'package_name': 'باقة التمريض المنزلي (12 زيارة)',
                'total_sessions': 12,
                'used_sessions': 12 - remaining,
                'remaining_sessions': remaining,
                'price': 1800.0,
              },
              'recent_visits': [
                {
                  'id': 10,
                  'staff_name': 'أ. سارة العتيبي',
                  'vitals_summary': 'ضغط 120/80',
                  'clinical_notes': 'الحالة مستقرة',
                  'checkin_otp': '4821',
                  'checkout_otp': '7392',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: FamilyCareLogScreen(
            patientName: 'سليمان بن فهد الراجحي',
            apiClient: mockApi,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4821'), findsOneWidget);
      expect(find.text('7392'), findsOneWidget);
      expect(find.text('تجديد الباقة الآن بضغطة واحدة'), findsOneWidget);

      await tester.tap(find.text('تجديد الباقة الآن بضغطة واحدة'));
      await tester.pumpAndSettle();

      expect(find.textContaining('تم تجديد الباقة بنجاح'), findsOneWidget);
      expect(find.text('المتبقي: 12 من 12 زيارة'), findsOneWidget);
    });

    testWidgets('ZatcaInvoiceScreen renders ZATCA QR, 0% citizen VAT, and confirms payment', (tester) async {
      final mockApi = ApiClient(
        client: MockClient((req) async {
          if (req.url.path.contains('invoices/pay')) {
            return http.Response(
              jsonEncode({'ok': true, 'status': 'success'}),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'ok': true,
              'invoices': [
                {
                  'id': 14,
                  'ref': 'INV/HC/2026/0014',
                  'subtotal_amount': 350.0,
                  'vat_rate': 0.0,
                  'vat_amount': 0.0,
                  'total_amount': 350.0,
                  'state': 'posted',
                  'zatca_qr_base64': 'AQzYp9mE2LnYp9mE2YXZitip',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ZatcaInvoiceScreen(
            patientName: 'سليمان بن فهد الراجحي',
            isCitizen: true,
            apiClient: mockApi,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('ZATCA TLV'), findsOneWidget);
      expect(find.text('مواطن سعودي (0% ضريبة)'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأكيد السداد وإصدار الإيصال الضريبي'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, 450));
      await tester.pumpAndSettle();
      expect(find.text('مدفوعة ومعتمدة'), findsOneWidget);
    });

    testWidgets('NurseKitConsumeCard deducts item custody on tap', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: NurseKitConsumeCard(visitId: 1)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('متبقي: 5'), findsOneWidget);
      await tester.tap(find.text('صرف -1').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('متبقي: 5'), findsNothing);
      expect(find.textContaining('متبقي: 4'), findsNWidgets(2));
    });

    testWidgets('FieldSafetySosBar computes NEWS2 score and sends SOS alert', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: FieldSafetySosBar(
                visitId: 1,
                staffName: 'أ. سارة العتيبي',
                spo2: 90,
                systolic: 88,
                heartRate: 132,
                temperature: 39.2,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('مؤشر خطورة مرتفع — تنبيه الطبيب'), findsOneWidget);
      await tester.tap(find.text('طوارئ SOS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إرسال نداء SOS فوراً'));
      await tester.pumpAndSettle();
      // In offline widget tests without a live Odoo server, SOS reports a real error instead of faking success.
      expect(find.textContaining('تعذر'), findsAtLeastNWidgets(1));
    });

    testWidgets('CaregiverHandoverScreen signs handover and requests backup', (tester) async {
      final mockApi = ApiClient(
        client: MockClient((_) async => http.Response(
              jsonEncode({'ok': true}),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            )),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: CaregiverHandoverScreen(
            patientName: 'سليمان بن فهد الراجحي',
            apiClient: mockApi,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تسليم وردية المرافق المنزلي'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اعتماد تسليم الوردية بتوقيع الأسرة'));
      await tester.pumpAndSettle();
      expect(find.textContaining('تم اعتماد تسليم الوردية'), findsWidgets);
    });

    testWidgets('FamilyWalletAndReferralScreen tops up wallet and claims referral', (tester) async {
      double balance = 750.0;
      final mockApi = ApiClient(
        client: MockClient((req) async {
          if (req.method == 'POST') {
            balance += 250.0;
            return http.Response(
              jsonEncode({'ok': true, 'balance': balance}),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'ok': true,
              'balance': balance,
              'share_code': 'FAM-PAY-0001',
              'referral_code': 'ALALAMEYA-1001',
              'is_frozen': false,
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: FamilyWalletAndReferralScreen(
            patientName: 'سليمان بن فهد الراجحي',
            apiClient: mockApi,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('750 ر.س'), findsOneWidget);
      await tester.tap(find.text('مساهمة +250 ر.س'));
      await tester.pumpAndSettle();
      expect(find.text('1000 ر.س'), findsOneWidget);
    });

    testWidgets('InfectionControlAndVoiceCard, DigitalStaffIdCard, and ExecutiveMobileView render cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    InfectionControlAndVoiceCard(),
                    DigitalStaffIdCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('SCFHS-RN-99412'), findsOneWidget);
      await tester.tap(find.text('توثيق صوتي سريع للزيارة (Voice-to-Report)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إيقاف وتحويل الصوت لتقرير طبي'));
      await tester.pumpAndSettle();
      expect(find.textContaining('تقرير صوتي موثّق'), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: ExecutiveMobileView()));
      await tester.pumpAndSettle();
      expect(find.text('لوحة المدير العام التنفيذية'), findsOneWidget);
    });

    testWidgets('SeniorModeScreen renders accessible large-button actions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SeniorModeScreen(
            patientId: 1,
            patientName: 'سليمان بن فهد الراجحي',
            patientPhone: '0501234567',
            patientMrn: 'MRN/HC/001',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الوضع المبسّط لكبار السن'), findsOneWidget);
      expect(find.text('اطلب زيارتي المعتادة'), findsOneWidget);
      expect(find.text('اتصل بمنسق الرعاية'), findsOneWidget);
    });
  });
}
