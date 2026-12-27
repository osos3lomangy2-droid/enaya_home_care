import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../localization/app_strings.dart';

class AppSettingsState {
  final ThemeMode themeMode;
  final bool isArabic;

  const AppSettingsState({
    this.themeMode = ThemeMode.light,
    this.isArabic = true,
  });

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    bool? isArabic,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      isArabic: isArabic ?? this.isArabic,
    );
  }
}

/// كيوبت لإدارة مظهر التطبيق (Light / Dark Mode) ولغة التطبيق (العربية / الإنجليزية)
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit() : super(const AppSettingsState());

  void toggleTheme() {
    final nextMode = state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(state.copyWith(themeMode: nextMode));
  }

  void setThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
  }

  void toggleLanguage() {
    final newLang = !state.isArabic;
    AppStrings.setLocale(newLang);
    emit(state.copyWith(isArabic: newLang));
  }

  void setLanguage(bool isArabic) {
    AppStrings.setLocale(isArabic);
    emit(state.copyWith(isArabic: isArabic));
  }
}

