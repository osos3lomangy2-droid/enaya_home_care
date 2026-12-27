import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/main.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/core/localization/app_strings.dart';

void main() {
  setUp(() async {
    AppStrings.setLocale(true);
    await initDependencyInjection();
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('Alalameya Home Care smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EnayaHospitalApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
