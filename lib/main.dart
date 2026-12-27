import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/design_system/app_colors.dart';
import 'core/di/injection_container.dart';
import 'core/logging/app_logger.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_settings_cubit.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Global uncaught error handlers (prevents silent crashes / logs safely)
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('FlutterError', details.exceptionAsString(), details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('PlatformError', error.toString(), error, stack);
    return true;
  };
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: AppColors.lightBackground,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.healing_rounded, size: 40, color: AppColors.primaryTeal),
              const SizedBox(height: 12),
              const Text(
                'حدث خطأ غير متوقع في عرض هذه الصفحة',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'يمكنك الرجوع للخلف وإعادة المحاولة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  };

  // Load environment variables (.env) safely
  await dotenv.load(fileName: ".env").catchError((e) {
    AppLogger.warn('Main', '.env not loaded, using defaults', e);
  });

  // Initialize Dependency Injection (GetIt)
  await initDependencyInjection();

  runApp(const EnayaHospitalApp());
}

class EnayaHospitalApp extends StatelessWidget {
  const EnayaHospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AppSettingsCubit>(),
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, state) {
          return MaterialApp(
            title: state.isArabic
                ? 'العالمية للرعاية المنزلية'
                : 'Alalameya Home Care',
            debugShowCheckedModeBanner: false,
            locale: state.isArabic ? const Locale('ar') : const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            builder: (context, child) {
              return Directionality(
                textDirection:
                    state.isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox(),
              );
            },
            home: const SplashPage(next: OnboardingGate(child: LoginScreen())),
          );
        },
      ),
    );
  }
}
