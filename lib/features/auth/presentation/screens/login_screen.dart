import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import '../../../../core/config/app_config.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/session_token_store.dart';
import '../../../../core/theme/app_settings_cubit.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'otp_screen.dart';
import '../../../home_care/presentation/views/home_care_catalog_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _phoneController = TextEditingController(
    text: AppConfig.isDev ? '0570108550' : '',
  );
  final _nameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = true;
  bool _isNewPatient = false;
  bool _obscurePassword = true;
  bool _isStaffLoggingIn = false;
  String _gender = 'male';
  String? _bloodGroup;

  bool get _isStaffEmailInput =>
      !_isNewPatient && _phoneController.text.trim().contains('@');

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _nationalIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onStaffLoginPressed(BuildContext context) async {
    final email = _phoneController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال البريد الإلكتروني وكلمة المرور'),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
      return;
    }

    setState(() => _isStaffLoggingIn = true);
    try {
      final user = await sl<AuthRemoteDataSource>().staffLogin(
        email: email,
        password: password,
      );
      await SessionTokenStore.saveUserSession(user.toJson());
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(user: user),
        ),
        (route) => false,
      );
    } on NetworkException catch (e) {
      if (!context.mounted) return;
      _showAuthErrorSnackBar(context, e.message, isConnectionError: true);
    } on ServerException catch (e) {
      if (!context.mounted) return;
      final isConn = e.message.contains('اتصال') ||
          e.message.contains('الوصول') ||
          e.message.contains('مهلة') ||
          e.message.contains('الشبكة');
      _showAuthErrorSnackBar(context, e.message, isConnectionError: isConn);
    } catch (_) {
      if (!context.mounted) return;
      _showAuthErrorSnackBar(
        context,
        'تعذر الاتصال بخادم الرعاية المنزلية. تحقق من الشبكة أو إعدادات السيرفر.',
        isConnectionError: true,
      );
    } finally {
      if (mounted) setState(() => _isStaffLoggingIn = false);
    }
  }

  void _showAuthErrorSnackBar(
    BuildContext context,
    String message, {
    required bool isConnectionError,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.vitalCritical,
          duration: Duration(seconds: isConnectionError ? 6 : 4),
          action: isConnectionError
              ? SnackBarAction(
                  label: 'إعدادات السيرفر',
                  textColor: Colors.white,
                  onPressed: () => _showServerSettingsDialog(context),
                )
              : null,
        ),
      );
  }

  void _onSendOtpPressed(BuildContext context) {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال رقم الجوال المسجل للمتابعة'),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    if (_isNewPatient && name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال الاسم الكامل للمريض الجديد'),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
      return;
    }

    final authCubit = context.read<AuthCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: authCubit,
          child: OtpScreen(
            phone: phone,
            name: _isNewPatient ? name : null,
            nationalId: _isNewPatient && _nationalIdController.text.trim().isNotEmpty
                ? _nationalIdController.text.trim()
                : null,
            gender: _isNewPatient ? _gender : null,
            bloodGroup: _isNewPatient ? _bloodGroup : null,
          ),
        ),
      ),
    );
  }

  void _showServerSettingsDialog(BuildContext context) {
    final urlController = TextEditingController(text: ApiEndpoints.baseUrl);
    String pingResult = '';
    bool isTesting = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                const Icon(Icons.dns_rounded, color: AppColors.primaryTeal),
                const SizedBox(width: 8),
                Text(
                  AppStrings.serverSettingsTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.odooBaseUrl,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: urlController,
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.quickPresets,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        label: Text(AppStrings.presetWifi),
                        onPressed: () {
                          setDialogState(() {
                            urlController.text = ApiEndpoints.localWifiUrl;
                          });
                        },
                      ),
                      ActionChip(
                        label: Text(AppStrings.presetUsb),
                        onPressed: () {
                          setDialogState(() {
                            urlController.text = ApiEndpoints.usbReverseUrl;
                          });
                        },
                      ),
                      ActionChip(
                        label: Text(AppStrings.presetEmulator),
                        onPressed: () {
                          setDialogState(() {
                            urlController.text = ApiEndpoints.emulatorUrl;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.getSurface(context),
                      foregroundColor: AppColors.primaryTeal,
                      side: const BorderSide(color: AppColors.primaryTeal),
                    ),
                    onPressed: isTesting
                        ? null
                        : () async {
                            setDialogState(() {
                              isTesting = true;
                              pingResult = AppStrings.testingConnection;
                            });
                            try {
                              final testUrl = '${urlController.text.trim()}/api/homecare/ping';
                              final res = await http.get(Uri.parse(testUrl)).timeout(const Duration(seconds: 4));
                              if (res.statusCode == 200) {
                                setDialogState(() {
                                  pingResult = AppStrings.connectionSuccess;
                                });
                              } else {
                                setDialogState(() {
                                  pingResult = '${AppStrings.error}: ${res.statusCode}';
                                });
                              }
                            } catch (e) {
                              setDialogState(() {
                                pingResult = '${AppStrings.connectionFailed}$e';
                              });
                            } finally {
                              setDialogState(() {
                                isTesting = false;
                              });
                            }
                          },
                    icon: const Icon(Icons.network_check_rounded, size: 18),
                    label: Text(isTesting ? AppStrings.testingConnection : AppStrings.testConnection),
                  ),
                  if (pingResult.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      pingResult,
                      style: TextStyle(
                        fontSize: 12,
                        color: pingResult.contains('200') || pingResult.contains('بنجاح')
                            ? AppColors.vitalNormal
                            : AppColors.vitalCritical,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(AppStrings.cancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  ApiEndpoints.baseUrl = urlController.text.trim();
                  Navigator.pop(dialogCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${AppStrings.serverSavedSnackbar}${ApiEndpoints.baseUrl}')),
                  );
                },
                child: Text(AppStrings.save),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Theme Mode Toggle (Light / Dark) — إعدادات الخادم مخفية بالضغط المطوّل على الشعار فقط
          BlocBuilder<AppSettingsCubit, AppSettingsState>(
            builder: (context, settingsState) {
              final isDark = settingsState.themeMode == ThemeMode.dark;
              return IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: AppColors.getPrimary(context),
                ),
                tooltip: isDark ? AppStrings.themeLight : AppStrings.themeDark,
                onPressed: () => context.read<AppSettingsCubit>().toggleTheme(),
              );
            },
          ),
          // Language Toggle
          BlocBuilder<AppSettingsCubit, AppSettingsState>(
            builder: (context, settingsState) {
              return TextButton.icon(
                onPressed: () => context.read<AppSettingsCubit>().toggleLanguage(),
                icon: Icon(
                  Icons.language_rounded,
                  size: 16,
                  color: AppColors.getPrimary(context),
                ),
                label: Text(
                  settingsState.isArabic ? 'English' : 'عربي',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.getPrimary(context),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) async {
                  if (state is AuthSuccess) {
                    await SessionTokenStore.saveUserSession(state.user.toJson());
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => DashboardScreen(
                          user: state.user,
                          patient: state.patient,
                        ),
                      ),
                      (route) => false,
                    );
                  } else if (state is AuthError) {
                    final isConn = state.message.contains('اتصال') ||
                        state.message.contains('الوصول') ||
                        state.message.contains('مهلة') ||
                        state.message.contains('الشبكة');
                    _showAuthErrorSnackBar(
                      context,
                      state.message,
                      isConnectionError: isConn,
                    );
                  }
                },
                builder: (context, state) {
                  final isLoading = state is AuthLoading;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // شعار وهوية عناية للرعاية المنزلية
                      Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 268),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.getCardBg(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.getBorder(context),
                              width: 1,
                            ),
                          ),
                          child: Image.asset(
                            'assets/images/enaya_logo.png',
                            height: 52,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.local_hospital_rounded,
                              size: 40,
                              color: AppColors.getPrimary(context),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.loginWelcomeTitle,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.loginWelcomeSub,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: AppColors.getTextSecondary(context),
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // بطاقة الدخول الموحدة (Unified Medical Card)
                      EnayaCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // تبديل بين تسجيل الدخول وحساب مريض جديد
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.getSurface(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.getBorder(context)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() => _isNewPatient = false),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                                        decoration: BoxDecoration(
                                          color: !_isNewPatient
                                              ? AppColors.getPrimary(context)
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(9),
                                        ),
                                        alignment: Alignment.center,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            'تسجيل الدخول',
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: !_isNewPatient
                                                  ? Colors.white
                                                  : AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() => _isNewPatient = true),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                                        decoration: BoxDecoration(
                                          color: _isNewPatient
                                              ? AppColors.getPrimary(context)
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(9),
                                        ),
                                        alignment: Alignment.center,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            'حساب مريض جديد',
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: _isNewPatient
                                                  ? Colors.white
                                                  : AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _isNewPatient ? 'إنشاء ملف مريض جديد' : AppStrings.quickLoginMobile,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getHeading(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isNewPatient
                                  ? 'أدخل بياناتك الأساسية لإنشاء ملفك الطبي والتحقق عبر رمز الجوال'
                                  : 'أدخل رقم جوالك المسجل لاستلام رمز التحقق الطبي والمتابعة فوراً',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.getTextSecondary(context),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (_isNewPatient) ...[
                              TextField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.getTextPrimary(context),
                                ),
                                decoration: InputDecoration(
                                  labelText: 'الاسم الكامل *',
                                  hintText: 'أدخل الاسم الثلاثي',
                                  filled: true,
                                  fillColor: AppColors.getSurface(context),
                                  prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.getPrimary(context)),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _nationalIdController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.getTextPrimary(context),
                                ),
                                decoration: InputDecoration(
                                  labelText: 'رقم الهوية / الإقامة',
                                  hintText: '10XXXXXXXX',
                                  filled: true,
                                  fillColor: AppColors.getSurface(context),
                                  prefixIcon: Icon(Icons.badge_outlined, color: AppColors.getPrimary(context)),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setState(() => _gender = 'male'),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: _gender == 'male'
                                              ? AppColors.getPrimary(context).withValues(alpha: 0.12)
                                              : AppColors.getSurface(context),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: _gender == 'male'
                                                ? AppColors.getPrimary(context)
                                                : AppColors.getBorder(context),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'ذكر',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: _gender == 'male'
                                                ? AppColors.getPrimary(context)
                                                : AppColors.getTextSecondary(context),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setState(() => _gender = 'female'),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: _gender == 'female'
                                              ? AppColors.getPrimary(context).withValues(alpha: 0.12)
                                              : AppColors.getSurface(context),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: _gender == 'female'
                                                ? AppColors.getPrimary(context)
                                                : AppColors.getBorder(context),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'أنثى',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: _gender == 'female'
                                                ? AppColors.getPrimary(context)
                                                : AppColors.getTextSecondary(context),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: _bloodGroup,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: 'فصيلة الدم (اختياري)',
                                  filled: true,
                                  fillColor: AppColors.getSurface(context),
                                  prefixIcon: Icon(Icons.bloodtype_outlined, color: AppColors.getPrimary(context)),
                                ),
                                items: const ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                                    .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                                    .toList(),
                                onChanged: (val) => setState(() => _bloodGroup = val),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // حقل رقم الجوال أو البريد الإلكتروني
                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.emailAddress,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(context),
                                letterSpacing: 0.5,
                              ),
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: 'رقم الجوال أو البريد الإلكتروني',
                                hintText: '05X XXX XXXX أو doctor@enayahomecare.sa',
                                filled: true,
                                fillColor: AppColors.getSurface(context),
                                prefixIcon: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_phoneController.text.contains('@') || RegExp(r'[a-zA-Z]').hasMatch(_phoneController.text)) ...[
                                          Icon(Icons.alternate_email_rounded, size: 16, color: AppColors.getPrimary(context)),
                                          const SizedBox(width: 4),
                                          Text(
                                            'حساب',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                        ] else ...[
                                          Icon(Icons.phone_iphone_rounded, size: 16, color: AppColors.getPrimary(context)),
                                          const SizedBox(width: 4),
                                          Text(
                                            AppStrings.saudiCode,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                suffixIcon: Icon(
                                  _phoneController.text.contains('@') ? Icons.email_rounded : Icons.smartphone_rounded,
                                  color: AppColors.getPrimary(context),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            if (_isStaffEmailInput) ...[
                              TextField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textDirection: TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText: 'كلمة المرور',
                                  hintText: '••••••••',
                                  filled: true,
                                  fillColor: AppColors.getSurface(context),
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    color: AppColors.getPrimary(context),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: AppColors.getTextSecondary(context),
                                    ),
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // خيار تذكر رقم الجوال
                            InkWell(
                              onTap: () => setState(() => _rememberMe = !_rememberMe),
                              borderRadius: BorderRadius.circular(6),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AppColors.getPrimary(context),
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                      onChanged: (val) {
                                        setState(() => _rememberMe = val ?? true);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      AppStrings.rememberMobile,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.getTextSecondary(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: AppSpacing.md),

                            // زر الدخول (OTP للمريض أو كلمة مرور للطاقم)
                            EnayaButton(
                              text: _isStaffEmailInput
                                  ? 'تسجيل دخول الكادر الطبي'
                                  : AppStrings.sendOtpButton,
                              isLoading: isLoading || _isStaffLoggingIn,
                              icon: _isStaffEmailInput
                                  ? Icons.login_rounded
                                  : Icons.send_to_mobile_rounded,
                              onPressed: () => _isStaffEmailInput
                                  ? _onStaffLoginPressed(context)
                                  : _onSendOtpPressed(context),
                            ),
                            if (!_isStaffEmailInput) ...[
                              const SizedBox(height: AppSpacing.xs),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.getPrimary(context),
                                  minimumSize: const Size.fromHeight(44),
                                ),
                                icon: const Icon(Icons.explore_outlined, size: 18),
                                label: Text(
                                  AppStrings.tr(
                                    'تصفح الخدمات والأسعار كزائر',
                                    'Browse services & prices as guest',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const HomeCareCatalogScreen(
                                      patientId: 0,
                                      patientName: '',
                                      patientPhone: '',
                                      patientMrn: '',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // تذييل المساعدة والدعم المباشر الهادئ
                      Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: InkWell(
                            onLongPress: () => _showServerSettingsDialog(context),
                            child: TextButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('خدمة وتنسيق رعاية المرضى: 920000000')),
                                );
                              },
                              icon: Icon(Icons.support_agent_rounded, size: 18, color: AppColors.getPrimary(context)),
                              label: Text(
                                '${AppStrings.patientSupportTitle} (24/7) • 920000000',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.getTextSecondary(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
