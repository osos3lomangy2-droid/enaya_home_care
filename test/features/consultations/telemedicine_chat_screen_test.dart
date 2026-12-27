import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/features/consultations/presentation/views/telemedicine_chat_screen.dart';

void main() {
  setUp(() async {
    await initDependencyInjection();
    sl.unregister<http.Client>();
    sl.registerLazySingleton<http.Client>(() => MockClient((req) async {
          if (req.url.path.contains('messages')) {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'status': 'success',
                'message_data': {
                  'id': 9009,
                  'sender_type': body['sender_type'] ?? 'patient',
                  'sender_name': body['sender_name'] ?? 'عبدالرحمن الشهري',
                  'content': body['content'],
                  'timestamp': '2026-12-26 15:00',
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'consultations': [
                {
                  'id': 901,
                  'name': 'CNS/2026/00901',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'doctor_name': 'د. خالد عبد الرحمن',
                  'doctor_specialty': 'استشاري الطب الباطني',
                  'date': '2026-11-28 15:30',
                  'consultation_type': 'video',
                  'consultation_type_label': 'استشارة مرئية',
                  'state': 'in_progress',
                  'state_label': 'جارية',
                  'meeting_link': 'https://meet.alalameya.sa/cns-901',
                  'chief_complaint': 'متابعة قراءات ضغط الدم',
                  'doctor_recommendations': 'الاستمرار على الجرعة',
                  'messages': [
                    {
                      'id': 9003,
                      'sender_type': 'patient',
                      'sender_name': 'عبدالرحمن الشهري',
                      'content': 'أهلاً دكتور خالد، قراءة الضغط اليوم 124/80 والالتزام بالدواء منتظم.',
                      'timestamp': '2026-11-28 15:30',
                    },
                  ],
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

  group('TelemedicineChatScreen Widget Tests', () {
    testWidgets('Displays patient header, doctor card, and messages cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TelemedicineChatScreen(
              patientId: 101,
              patientName: 'عبدالرحمن الشهري',
              patientMrn: 'MRN-2026-9021',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('عبدالرحمن الشهري'), findsWidgets);
      expect(find.text('MRN-2026-9021'), findsOneWidget);
      expect(find.text('د. خالد عبد الرحمن'), findsWidgets);
      expect(find.text('متصل الآن'), findsOneWidget);
      expect(find.text('انضمام للمكالمة المرئية'), findsOneWidget);
      expect(find.textContaining('قراءة الضغط اليوم 124/80'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Writing and sending a new message appends it to chat', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TelemedicineChatScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const newMsg = 'شكراً دكتور، تم قياس الضغط الآن وكان 120/78.';
      await tester.enterText(find.byType(TextField), newMsg);
      await tester.pump();

      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text(newMsg), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tapping quick inquiry chip populates text field', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: TelemedicineChatScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const chipText = 'استفسار عن جرعة الدواء';
      await tester.tap(find.text(chipText));
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, chipText);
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
              child: TelemedicineChatScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

