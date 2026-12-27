import 'package:flutter/material.dart';

/// شاشة اسبلاش متحركة لـ Enaya Extended Care.
/// الاستخدام: home: SplashPage(next: const LoginScreen())
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.next});
  final Widget next;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const double _logoAspect = 1400 / 324;

  // 2900ms = ~2400ms للحركة + ~500ms ثبات قبل الانتقال (بدون Timer لتوافق الاختبارات)
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2900),
  );

  // الرمز: يكبر مع fade
  late final Animation<double> _markFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.29, curve: Curves.easeOut),
  );
  late final Animation<double> _markScale = Tween<double>(begin: 0.6, end: 1.0)
      .animate(CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.41, curve: Curves.easeOutBack),
  ));

  // الاسم: يظهر ويتحرك من اليمين لمكانه
  late final Animation<double> _textFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.33, 0.66, curve: Curves.easeOut),
  );
  late final Animation<Offset> _textSlide =
      Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero).animate(
    CurvedAnimation(
      parent: _c,
      curve: const Interval(0.33, 0.66, curve: Curves.easeOutCubic),
    ),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, _, _) => widget.next,
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        ));
      }
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.78;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: width,
            height: width / _logoAspect,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FadeTransition(
                  opacity: _markFade,
                  child: ScaleTransition(
                    scale: _markScale,
                    alignment: const Alignment(-0.6, 0),
                    child: Image.asset('assets/images/brand/logo_mark.png'),
                  ),
                ),
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Image.asset('assets/images/brand/logo_text.png'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
