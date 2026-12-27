import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/core/localization/app_strings.dart';
import 'package:enaya_home_care/core/theme/app_settings_cubit.dart';
import 'package:enaya_home_care/features/auth/presentation/screens/login_screen.dart';
import 'package:enaya_home_care/features/auth/presentation/screens/otp_screen.dart';
import 'package:enaya_home_care/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Auth Screens Overflow Tests', () {
    testWidgets('LoginScreen does not overflow on small screen (320px) with 1.5 textScale', (tester) async {
      AppStrings.setLocale(true);
      await initDependencyInjection();

      tester.view.physicalSize = const Size(320 * 2.0, 568 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        sl.reset();
      });

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => AppSettingsCubit(),
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              textScaler: TextScaler.linear(1.5),
            ),
            child: const MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: LoginScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final err = tester.takeException();
      expect(err, isNull);
    });

    testWidgets('OtpScreen does not overflow on small screen (320px) with 1.5 textScale', (tester) async {
      AppStrings.setLocale(true);
      await initDependencyInjection();

      tester.view.physicalSize = const Size(320 * 2.0, 568 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        sl.reset();
      });

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => AppSettingsCubit(),
          child: BlocProvider(
            create: (_) => sl<AuthCubit>(),
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 568),
                textScaler: TextScaler.linear(1.5),
              ),
              child: const MaterialApp(
                home: Directionality(
                  textDirection: TextDirection.rtl,
                  child: OtpScreen(phone: '0570108550', name: 'أسامة'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final err = tester.takeException();
      expect(err, isNull);
    });
  });
}
