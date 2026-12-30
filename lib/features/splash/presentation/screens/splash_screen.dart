import 'package:flutter/material.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/network/session_token_store.dart';
import 'package:enaya_home_care/features/auth/data/models/hospital_user_model.dart';
import 'package:enaya_home_care/features/dashboard/presentation/screens/dashboard_screen.dart';

/// شاشة اسبلاش راقية لعناية للرعاية المنزلية (Enaya Home Care).
/// - خلفية نظيفة (#FFFFFF) متطابقة تماماً مع Native Splash
/// - حركة سلسة لشعار عناية ثم ظهور نصي حاد بخط Cairo (بدون صور نصية مبكسلة)
/// - شريط تقدم رفيع أنيق بسمك 2px ولون #137A87 أسفل الشاشة
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.next});
  final Widget next;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  // 2600ms = حركة سلسة + ثبات قصير قبل الانتقال (بدون Timer لتوافق الاختبارات)
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  late final Animation<double> _markFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
  );

  late final Animation<double> _markScale = Tween<double>(begin: 0.72, end: 1.0)
      .animate(CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
  ));

  late final Animation<double> _textFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.28, 0.62, curve: Curves.easeOut),
  );

  late final Animation<Offset> _textSlide =
      Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
    CurvedAnimation(
      parent: _c,
      curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.08, 0.92, curve: Curves.easeInOut),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _navigateAfterSplash();
      }
    });
    _c.forward();
  }

  Future<void> _navigateAfterSplash() async {
    Widget destination = widget.next;
    try {
      final token = await SessionTokenStore.getToken();
      final savedUser = await SessionTokenStore.getSavedUserSession();
      if (token != null &&
          token.trim().isNotEmpty &&
          savedUser != null &&
          savedUser.isNotEmpty) {
        final restoredUser = HospitalUserModel.fromJson(savedUser);
        destination = DashboardScreen(user: restoredUser);
      }
    } catch (_) {
      destination = widget.next;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              FadeTransition(
                opacity: _markFade,
                child: ScaleTransition(
                  scale: _markScale,
                  child: Container(
                    width: 88,
                    height: 88,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.lightBorder,
                        width: 1,
                      ),
                    ),
                    child: Image.asset(
                      'assets/images/enaya_icon.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              FadeTransition(
                opacity: _textFade,
                child: SlideTransition(
                  position: _textSlide,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'عناية للرعاية المنزلية',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.headingPetrol,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'ENAYA HOME CARE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 3.2,
                          color: AppColors.primaryTeal,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: SizedBox(
                  width: 168,
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: _progress.value,
                          minHeight: 2,
                          backgroundColor: AppColors.lightBorder,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryTeal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
