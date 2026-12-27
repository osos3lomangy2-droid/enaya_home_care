import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/logging/app_logger.dart';

/// Shows [OnboardingScreen] once on first app launch, then goes straight to [child].
class OnboardingGate extends StatefulWidget {
  final Widget child;
  const OnboardingGate({super.key, required this.child});

  static const String prefKey = 'onboarding_completed_v1';

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool? _completed;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final done = prefs.getBool(OnboardingGate.prefKey) ?? false;
      if (mounted) setState(() => _completed = done);
    } catch (e) {
      AppLogger.warn('OnboardingGate', 'SharedPreferences unavailable, skipping onboarding', e);
      if (mounted) setState(() => _completed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_completed == null) {
      return Scaffold(backgroundColor: AppColors.getBackground(context));
    }
    if (_completed == true) {
      return widget.child;
    }
    return OnboardingScreen(
      onFinished: () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(OnboardingGate.prefKey, true);
        } catch (e) {
          AppLogger.warn('OnboardingGate', 'Could not persist onboarding flag', e);
        }
        if (mounted) setState(() => _completed = true);
      },
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const OnboardingScreen({super.key, required this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.home_work_rounded,
      title: 'رعاية طبية مرخّصة في راحة منزلك',
      subtitle:
          'تمريض منزلي، طبيب منزلي، علاج طبيعي، تحاليل، أشعة، وتطعيمات تصلك أينما كنت.',
      accentIsGreen: false,
    ),
    _OnboardingSlide(
      icon: Icons.verified_user_rounded,
      title: 'طاقم مرخّص وخصوصية تامة لمنزلك',
      subtitle:
          'ممارسون معتمدون من الهيئة السعودية للتخصصات الصحية (SCFHS) مع اختيار جنس الكادر وخصوصية كاملة.',
      accentIsGreen: false,
    ),
    _OnboardingSlide(
      icon: Icons.payments_rounded,
      title: 'شفافية كاملة ودفع مسبق بدون مفاجآت',
      subtitle:
          'أسعار واضحة قبل الحجز، دفع مسبق بالبطاقة (مدى/فيزا) أو نقداً قبل بدء الخدمة، و0% ضريبة للمواطن.',
      accentIsGreen: true,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_index < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.getPrimary(context);
    final heading = AppColors.getHeading(context);
    final secondary = AppColors.getTextSecondary(context);
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                child: TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    widget.onFinished();
                  },
                  child: Text(
                    'تخطي',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: secondary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) {
                  final slide = _slides[i];
                  final accent = slide.accentIsGreen ? AppColors.accentEmerald : primary;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(slide.icon, size: 46, color: accent),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: heading,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: secondary,
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? primary : AppColors.getBorder(context),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      onPressed: _next,
                      child: Text(
                        isLast ? 'ابدأ الآن' : 'التالي',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool accentIsGreen;

  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentIsGreen,
  });
}
