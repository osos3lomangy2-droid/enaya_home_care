import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:enaya_home_care/core/network/session_token_store.dart';
import 'package:enaya_home_care/features/auth/data/models/hospital_user_model.dart';
import 'package:enaya_home_care/features/dashboard/presentation/screens/dashboard_screen.dart';

/// شاشة اسبلاش Flagship متحركة واحترافية لعناية للرعاية المنزلية (Enaya Home Care).
/// - خلفية متدرجة فخمة بألوان الهوية (#07353D -> #0C505B -> #137A87) + هالة ضوئية مركزية
/// - ميدالية شعار دائرية 112x112 بحركة Spring Scale + حلقتين نبضيتين (Pulse Rings)
/// - ظهور متدرّج للنص (Slide + Fade) ومؤشر تقدم سفلي رفيع 3px
/// - AnimationController واحد بدون Timer خارجي لتوافق كامل مع اختبارات Flutter وdisableAnimations
/// - استرجاع تلقائي لجلسة المستخدم من SessionTokenStore
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.next});
  final Widget next;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const Color _bgDeep = Color(0xFF07353D);
  static const Color _bgPetrol = Color(0xFF0C505B);
  static const Color _bgTeal = Color(0xFF137A87);

  bool _navigated = false;
  bool _animationStarted = false;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  late final Animation<double> _medallionFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
  );

  late final Animation<double> _medallionScale =
      Tween<double>(begin: 0.62, end: 1.0).animate(
    CurvedAnimation(
      parent: _c,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack),
    ),
  );

  late final Animation<double> _pulseRing1 = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.16, 0.72, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _pulseRing2 = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.36, 0.92, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _titleFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.26, 0.56, curve: Curves.easeOut),
  );

  late final Animation<Offset> _titleSlide =
      Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero).animate(
    CurvedAnimation(
      parent: _c,
      curve: const Interval(0.26, 0.58, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _subtitleFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.42, 0.72, curve: Curves.easeOut),
  );

  late final Animation<Offset> _subtitleSlide =
      Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero).animate(
    CurvedAnimation(
      parent: _c,
      curve: const Interval(0.42, 0.74, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.08, 0.94, curve: Curves.easeInOut),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _navigateAfterSplash();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationStarted) return;
    _animationStarted = true;

    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _c.value = 1.0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _navigateAfterSplash();
      });
    } else {
      _c.forward();
    }
  }

  Future<void> _navigateAfterSplash() async {
    if (_navigated) return;
    _navigated = true;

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

  Widget _buildPulseRing(Animation<double> anim) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        final t = anim.value;
        if (t <= 0.0 || t >= 1.0) return const SizedBox.shrink();
        final scale = 1.0 + (t * 0.78);
        final opacity = (1.0 - t) * 0.36;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: opacity),
                width: 1.8,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgDeep, _bgPetrol, _bgTeal],
              stops: [0.0, 0.52, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // هالة ضوئية ناعمة في المنتصف (Radial Glow)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.14),
                      radius: 0.72,
                      colors: [
                        Colors.white.withValues(alpha: 0.16),
                        Colors.white.withValues(alpha: 0.04),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const Spacer(),
                      // ميدالية الشعار + الحلقتان النبضيتان
                      SizedBox(
                        width: 210,
                        height: 210,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            _buildPulseRing(_pulseRing1),
                            _buildPulseRing(_pulseRing2),
                            FadeTransition(
                              opacity: _medallionFade,
                              child: ScaleTransition(
                                scale: _medallionScale,
                                child: Container(
                                  width: 112,
                                  height: 112,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.22),
                                        blurRadius: 28,
                                        offset: const Offset(0, 12),
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withValues(alpha: 0.18),
                                        blurRadius: 18,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Image.asset(
                                    'assets/images/enaya_icon.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // العنوان الرئيسي + الاسم الإنجليزي
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'عناية للرعاية المنزلية',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.28,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'ENAYA HOME CARE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 3.5,
                                  color: Colors.white.withValues(alpha: 0.85),
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // السطر الفرعي الهادئ
                      FadeTransition(
                        opacity: _subtitleFade,
                        child: SlideTransition(
                          position: _subtitleSlide,
                          child: Text(
                            'رعاية طبية منزلية بمعايير عالمية',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.72),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // شريط التقدم السفلي الرفيع (3px)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 38),
                        child: SizedBox(
                          width: 184,
                          child: AnimatedBuilder(
                            animation: _progress,
                            builder: (context, _) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: _progress.value,
                                  minHeight: 3,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.20),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    Colors.white,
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
            ],
          ),
        ),
      ),
    );
  }
}
