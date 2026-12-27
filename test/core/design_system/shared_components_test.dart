import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_button.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_card.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_shimmer.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_empty_state.dart';

void main() {
  group('Phase 3 Shared UI Components Tests', () {
    testWidgets('EnayaButton renders text, icon, and enforces minimum 48dp height', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: EnayaButton(
                text: 'حجز موعد',
                icon: Icons.calendar_today,
                onPressed: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('حجز موعد'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);

      final buttonFinder = find.byType(ElevatedButton);
      expect(buttonFinder, findsOneWidget);
      final size = tester.getSize(buttonFinder);
      expect(size.height, greaterThanOrEqualTo(48.0));

      await tester.tap(buttonFinder);
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('EnayaButton shows loading spinner and disables clicks when isLoading is true', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: EnayaButton(
                text: 'تحميل',
                isLoading: true,
                onPressed: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('تحميل'), findsNothing);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(tapped, isFalse);
    });

    testWidgets('EnayaButton supports secondary, outlined, and text variants', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                EnayaButton.secondary(text: 'ثانوي', onPressed: () {}),
                EnayaButton.outlined(text: 'محدد', onPressed: () {}),
                EnayaButton.textButton(text: 'نصي', onPressed: () {}),
              ],
            ),
          ),
        ),
      );

      expect(find.text('ثانوي'), findsOneWidget);
      expect(find.text('محدد'), findsOneWidget);
      expect(find.text('نصي'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('EnayaCard renders solid surface with 1px border and handles onTap', (tester) async {
      bool cardTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: EnayaCard(
                onTap: () => cardTapped = true,
                child: const Text('محتوى البطاقة'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('محتوى البطاقة'), findsOneWidget);
      expect(find.byType(InkWell), findsOneWidget);

      await tester.tap(find.byType(EnayaCard));
      await tester.pumpAndSettle();
      expect(cardTapped, isTrue);
    });

    testWidgets('EnayaShimmer renders box, card, listItem, and vital skeletons', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  EnayaShimmer.box(width: 100, height: 20),
                  EnayaShimmer.card(),
                  EnayaShimmer.listItem(),
                  EnayaShimmer.vital(),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(EnayaShimmer), findsNWidgets(4));
      // Pump a frame to verify animation tick runs cleanly
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('EnayaEmptyState renders icon, title, message, and executes action', (tester) async {
      bool actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EnayaEmptyState(
              icon: Icons.folder_open_rounded,
              title: 'لا توجد فواتير',
              message: 'جميع مستحقاتك مسددة بالكامل',
              actionLabel: 'تحديث البيانات',
              onAction: () => actionTriggered = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.folder_open_rounded), findsOneWidget);
      expect(find.text('لا توجد فواتير'), findsOneWidget);
      expect(find.text('جميع مستحقاتك مسددة بالكامل'), findsOneWidget);
      expect(find.text('تحديث البيانات'), findsOneWidget);

      await tester.tap(find.text('تحديث البيانات'));
      await tester.pump();
      expect(actionTriggered, isTrue);
    });
  });
}
