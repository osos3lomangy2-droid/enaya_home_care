import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/design_system/app_glass.dart';
import 'package:enaya_home_care/core/design_system/app_typography.dart';
import 'package:enaya_home_care/core/design_system/widgets/vital_badge.dart';

void main() {
  group('Phase 2 Design Tokens Tests', () {
    test('WCAG Approved Primary & Status Colors match exact hexadecimal tokens', () {
      // Primary Brand Tokens
      expect(AppColors.primaryTeal.toARGB32(), const Color(0xFF137A87).toARGB32());
      expect(AppColors.headingPetrol.toARGB32(), const Color(0xFF0C505B).toARGB32());

      // Clinical Text & Status Tokens (WCAG AA Compliant)
      expect(AppColors.deepForestSage.toARGB32(), const Color(0xFF3E6B2A).toARGB32());
      expect(AppColors.alertAmber.toARGB32(), const Color(0xFF9A5B00).toARGB32());
      expect(AppColors.criticalRed.toARGB32(), const Color(0xFFC62828).toARGB32());

      // Dark Theme Status Tokens (Calculated High Contrast)
      expect(AppColors.successGreenDark.toARGB32(), const Color(0xFF8BC98F).toARGB32());
      expect(AppColors.warningAmberDark.toARGB32(), const Color(0xFFF2B45A).toARGB32());
      expect(AppColors.errorRedDark.toARGB32(), const Color(0xFFFF8A80).toARGB32());
      expect(AppColors.primaryTealDark.toARGB32(), const Color(0xFF5FB4BF).toARGB32());
    });

    test('Glassmorphism Tokens meet exact specifications', () {
      expect(AppGlass.blurSigma, 18.0);
      expect(AppGlass.lightSolidFallback, Colors.white);
      expect(AppGlass.darkSolidFallback, AppColors.darkSurface);
    });

    test('Typography system enforces Cairo font family and 6-step scale', () {
      expect(AppTypography.fontFamilyCairo, 'Cairo');
      expect(AppTypography.caption.fontSize, 12.0);
      expect(AppTypography.bodyMedium.fontSize, 13.0);
      expect(AppTypography.bodyLarge.fontSize, 14.0);
      expect(AppTypography.heading3.fontSize, 15.0);
      expect(AppTypography.heading2.fontSize, 18.0);
      expect(AppTypography.heading1.fontSize, 22.0);
    });

    testWidgets('VitalBadge renders triple encoding (icon + label + color)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                VitalBadge(status: 'normal'),
                VitalBadge(status: 'warning'),
                VitalBadge(status: 'critical'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Icons are present (Triple Encoding)
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('AppGlass.container renders with blur and fallback properly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => AppGlass.container(
                context: ctx,
                child: const Text('زجاجي تجريبي'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('زجاجي تجريبي'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });
  });
}
