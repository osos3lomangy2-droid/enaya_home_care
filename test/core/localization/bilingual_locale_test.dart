import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/core/localization/app_strings.dart';
import 'package:enaya_home_care/core/theme/app_settings_cubit.dart';
import 'package:enaya_home_care/features/auth/domain/entities/patient_entity.dart';
import 'package:enaya_home_care/features/dashboard/presentation/views/overview_tab_view.dart';

void main() {
  setUp(() async {
    AppStrings.setLocale(true);
    await initDependencyInjection();
  });

  tearDown(() async {
    AppStrings.setLocale(true);
    await sl.reset();
  });

  test('AppStrings.setLocale(false) switches tr() and currencyLabel to English', () {
    expect(AppStrings.currencyLabel, 'ر.س');
    expect(AppStrings.tr('العالمية للرعاية المنزلية', 'Alalameya Home Care'), 'العالمية للرعاية المنزلية');

    AppStrings.setLocale(false);

    expect(AppStrings.currencyLabel, 'SAR');
    expect(AppStrings.tr('العالمية للرعاية المنزلية', 'Alalameya Home Care'), 'Alalameya Home Care');
  });

  testWidgets('AppSettingsCubit.toggleLanguage switches isArabic and TextDirection between rtl and ltr', (
    WidgetTester tester,
  ) async {
    final cubit = AppSettingsCubit();

    await tester.pumpWidget(
      BlocProvider<AppSettingsCubit>.value(
        value: cubit,
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, state) {
            return MaterialApp(
              locale: state.isArabic ? const Locale('ar') : const Locale('en'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: Directionality(
                textDirection: state.isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: Scaffold(
                  body: Text(AppStrings.tr('مرحباً', 'Welcome')),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(cubit.state.isArabic, isTrue);
    expect(Directionality.of(tester.element(find.text('مرحباً'))), TextDirection.rtl);

    cubit.toggleLanguage();
    await tester.pumpAndSettle();

    expect(cubit.state.isArabic, isFalse);
    expect(Directionality.of(tester.element(find.text('Welcome'))), TextDirection.ltr);

    cubit.toggleLanguage();
    await tester.pumpAndSettle();

    expect(cubit.state.isArabic, isTrue);
    expect(Directionality.of(tester.element(find.text('مرحباً'))), TextDirection.rtl);
    await cubit.close();
  });

  testWidgets('OverviewTabView renders in English at 320x640 with 1.5x text scale and zero overflow', (
    WidgetTester tester,
  ) async {
    AppStrings.setLocale(false);
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const testPatient = PatientEntity(
      id: 1,
      mrn: 'MRN-2026-9021',
      name: 'Abdulrahman Alshahri',
      phone: '+966500000001',
      gender: 'male',
      age: 68,
      bloodGroup: 'O+',
      isAdmitted: false,
      bedName: '',
    );

    final errors = <FlutterErrorDetails>[];
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Scaffold(
              body: OverviewTabView(
                patient: testPatient,
                onNavigateToTab: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    FlutterError.onError = prevOnError;

    expect(find.text('Home Care Services'), findsOneWidget);
    expect(find.text('Need help?'), findsOneWidget);
    expect(find.text('Clinical KPIs Hub'), findsNothing);
    expect(
      errors.where((e) => e.exceptionAsString().contains('overflowed')),
      isEmpty,
    );
  });
}

