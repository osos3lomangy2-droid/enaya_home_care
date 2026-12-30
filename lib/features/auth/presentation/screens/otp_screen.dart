import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/design_system/widgets/enaya_loaders.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/network/session_token_store.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

/// شاشة إدخال رمز التحقق الطبي (OTP Verification Screen)
/// تدعم التحقق بخطوتين (2FA) ومتوافقة مع المعايير الطبية لكبار السن وتجربة المستخدم
class OtpScreen extends StatefulWidget {
  final String phone;
  final String? name;
  final String? nationalId;
  final String? gender;
  final String? bloodGroup;

  const OtpScreen({
    super.key,
    required this.phone,
    this.name,
    this.nationalId,
    this.gender,
    this.bloodGroup,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  Timer? _autoVerifyTimer;
  int _countdownSeconds = 60;
  bool _isResendEnabled = false;
  bool _isVerifying = false;
  bool _isRequestingOtp = false;
  String? _debugOtp;
  String? _otpStatusError;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _requestLiveOtp();
  }

  String _extractErrorMessage(Object e) {
    if (e is ServerException) return e.message;
    if (e is NetworkException) return e.message;
    final raw = e.toString().replaceFirst('Exception: ', '').trim();
    if (raw.startsWith("Instance of '")) {
      return 'حدث خطأ غير متوقع أثناء الاتصال بالخادم، يرجى المحاولة مرة أخرى.';
    }
    return raw;
  }

  Future<void> _requestLiveOtp() async {
    if (mounted) {
      setState(() {
        _isRequestingOtp = true;
        _otpStatusError = null;
        _debugOtp = null;
      });
    }
    try {
      final res = await sl<AuthRemoteDataSource>().requestOtp(
        phone: widget.phone,
        name: widget.name,
        nationalId: widget.nationalId,
        gender: widget.gender,
        bloodGroup: widget.bloodGroup,
      );
      final rawDebugOtp = res['debug_otp']?.toString().trim() ?? '';
      if (mounted) {
        setState(() {
          _otpStatusError = null;
          _debugOtp = rawDebugOtp.isNotEmpty ? rawDebugOtp : null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _otpStatusError = _extractErrorMessage(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRequestingOtp = false;
        });
      }
    }
  }

  void _applyDebugOtpAndVerify() {
    final code = (_debugOtp ?? '').replaceAll(RegExp(r'\D'), '');
    if (code.length < 6 || _isVerifying) return;
    for (int i = 0; i < 6; i++) {
      _controllers[i].text = code[i];
    }
    FocusScope.of(context).unfocus();
    setState(() {});
    _autoVerifyTimer?.cancel();
    _autoVerifyTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && !_isVerifying) {
        _onVerifyPressed();
      }
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() {
      _countdownSeconds = 60;
      _isResendEnabled = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds > 0) {
        setState(() {
          _countdownSeconds--;
        });
      } else {
        setState(() {
          _isResendEnabled = true;
        });
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoVerifyTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final fn in _focusNodes) {
      fn.dispose();
    }
    super.dispose();
  }

  String get _currentOtp => _controllers.map((c) => c.text.trim()).join();

  String _formatMaskedPhone(String raw) {
    if (raw.contains('@')) {
      return raw;
    }
    if (raw.length >= 9) {
      final prefix = raw.substring(0, 4);
      final suffix = raw.substring(raw.length - 2);
      return '$prefix •••• $suffix';
    }
    return raw;
  }

  Future<void> _onVerifyPressed() async {
    final otp = _currentOtp;
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.otpInvalid),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      final verifiedUser = await sl<AuthRemoteDataSource>().verifyOtp(
        phone: widget.phone,
        otpCode: otp,
      );
      await SessionTokenStore.saveUserSession(verifiedUser.toJson());
      if (!mounted) return;
      setState(() => _isVerifying = false);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(user: verifiedUser),
        ),
        (route) => false,
      );
      return;
    } catch (e) {
      if (!mounted) return;
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_extractErrorMessage(e)),
          backgroundColor: AppColors.vitalCritical,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final maskedPhone = _formatMaskedPhone(widget.phone);

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          color: AppColors.getPrimary(context),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppStrings.otpScreenTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.getHeading(context),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) async {
            if (state is AuthSuccess) {
              await SessionTokenStore.saveUserSession(state.user.toJson());
              if (!context.mounted) return;
              setState(() => _isVerifying = false);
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
              setState(() => _isVerifying = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.vitalCritical,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading || _isVerifying;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: EnayaCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // أيقونة الرسالة النصية
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.sms_rounded,
                          size: 26,
                          color: AppColors.getPrimary(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text(
                      AppStrings.otpHeaderTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),

                    // رقم الجوال وتغيير الرقم بشكل مبسط
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            maskedPhone,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.getTextSecondary(context),
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            AppStrings.changeMobile,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.getPrimary(context),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    if (_isRequestingOtp) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.getPrimary(context).withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            EnayaInlineSpinner(
                              size: 16,
                              color: AppColors.getPrimary(context),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'جاري إصدار رمز التحقق...',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.getHeading(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ] else if (_debugOtp != null && _debugOtp!.isNotEmpty) ...[
                      InkWell(
                        onTap: _applyDebugOtpAndVerify,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.getPrimaryLight(context),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primaryTeal.withValues(alpha: 0.45),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.touch_app_rounded,
                                size: 18,
                                color: AppColors.primaryTeal,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.getHeading(context),
                                      height: 1.4,
                                    ),
                                    children: [
                                      const TextSpan(text: 'رمز التحقق (وضع التجربة): '),
                                      TextSpan(
                                        text: _debugOtp,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryTeal,
                                          letterSpacing: 1.4,
                                          fontFeatures: [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                      const TextSpan(text: ' — اضغط للتعبئة التلقائية'),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // خانات إدخال الـ OTP الستة
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (index) {
                            return Container(
                              width: 46,
                              height: 58,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              child: TextField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getHeading(context),
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  filled: true,
                                  fillColor: AppColors.getSurface(context),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: _controllers[index].text.isNotEmpty
                                          ? AppColors.getPrimary(context)
                                          : AppColors.getBorder(context),
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: AppColors.getPrimary(context),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value.isNotEmpty && index < 5) {
                                    _focusNodes[index + 1].requestFocus();
                                  } else if (value.isEmpty && index > 0) {
                                    _focusNodes[index - 1].requestFocus();
                                  }
                                  setState(() {});
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                    if (_otpStatusError != null && _otpStatusError!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.vitalCritical.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _otpStatusError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.vitalCritical,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.lg),

                    // إعادة إرسال الرسالة النصية فقط (بدون اتصال صوتي)
                    Center(
                      child: _isResendEnabled
                          ? TextButton.icon(
                              onPressed: () {
                                _startCountdown();
                                _requestLiveOtp();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تمت إعادة إرسال رمز التحقق برسالة نصية'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(
                                AppStrings.resendSms,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : Text(
                              '${AppStrings.resendIn}00:${_countdownSeconds.toString().padLeft(2, '0')}${AppStrings.seconds}',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.getTextSecondary(context),
                              ),
                            ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // زر التأكيد والمتابعة
                    EnayaButton(
                      text: AppStrings.confirmLogin,
                      isLoading: isLoading,
                      icon: Icons.verified_user_rounded,
                      onPressed: _onVerifyPressed,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
