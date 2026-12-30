import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';

/// نظام التحميل الاحترافي الموحد لعناية للرعاية المنزلية (Editorial Medical UI).
/// يستبدل مؤشرات CircularProgressIndicator البدائية بهياكل Shimmer ناعمة
/// ومؤشر هوية مركزي ومؤشر رفيع خاص بالأزرار فقط.
///
/// يلتزم بـ DESIGN_SYSTEM.md:
/// - ألوان Shimmer: #E6E9EC -> #F2F5F6 -> #E6E9EC
/// - بطاقات بيضاء #FFFFFF بحد 1px #E6E9EC وزوايا 12/16px
/// - حلقة الهوية البترولية/التيل (#0C505B / #137A87)

/// صندوق Shimmer ناعم بـ AnimationController و LinearGradient بدون حزم خارجية
class EnayaShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const EnayaShimmerBox({
    super.key,
    this.width,
    this.height = 14,
    this.borderRadius = AppSpacing.radiusSm,
    this.margin,
  });

  @override
  State<EnayaShimmerBox> createState() => _EnayaShimmerBoxState();
}

class _EnayaShimmerBoxState extends State<EnayaShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? const Color(0xFF1F2B30) : const Color(0xFFE6E9EC);
    final highlightColor =
        isDark ? const Color(0xFF2B3A40) : const Color(0xFFF2F5F6);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = -1.0 + (_controller.value * 3.0);
        return Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 1.0, 0),
              end: Alignment(slide + 1.0, 0),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.15, 0.5, 0.85],
            ),
          ),
        );
      },
    );
  }
}

/// هيكل قائمة تحميل احترافي يطابق بطاقات التطبيق (KPI + قوائم زيارات/خدمات/فواتير)
class EnayaSkeletonList extends StatelessWidget {
  final int itemCount;
  final bool showKpiHeader;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;

  const EnayaSkeletonList({
    super.key,
    this.itemCount = 4,
    this.showKpiHeader = false,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = AppColors.getCardBg(context);
    final borderColor = AppColors.getBorder(context);

    final children = <Widget>[
      if (showKpiHeader) ...[
        Row(
          children: [
            Expanded(child: _kpiCard(cardColor, borderColor)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _kpiCard(cardColor, borderColor)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      ...List.generate(
        itemCount,
        (i) => Padding(
          padding: EdgeInsets.only(bottom: i == itemCount - 1 ? 0 : 12),
          child: _listCard(cardColor, borderColor),
        ),
      ),
    ];

    if (shrinkWrap) {
      return Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }

    return ListView(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );
  }

  Widget _kpiCard(Color cardColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnayaShimmerBox(width: 34, height: 34, borderRadius: 10),
          SizedBox(height: 12),
          EnayaShimmerBox(width: 72, height: 20, borderRadius: 6),
          SizedBox(height: 8),
          EnayaShimmerBox(width: 104, height: 12, borderRadius: 6),
        ],
      ),
    );
  }

  Widget _listCard(Color cardColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnayaShimmerBox(width: 44, height: 44, borderRadius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EnayaShimmerBox(width: 150, height: 15, borderRadius: 6),
                SizedBox(height: 8),
                EnayaShimmerBox(
                    width: double.infinity, height: 12, borderRadius: 6),
                SizedBox(height: 8),
                EnayaShimmerBox(width: 96, height: 12, borderRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// مؤشر تحميل مركزي راقٍ: أيقونة عناية داخل حلقة بترولية/تيل رفيعة دوّارة
class EnayaBrandLoader extends StatefulWidget {
  final String? message;
  final double size;

  const EnayaBrandLoader({
    super.key,
    this.message,
    this.size = 56,
  });

  @override
  State<EnayaBrandLoader> createState() => _EnayaBrandLoaderState();
}

class _EnayaBrandLoaderState extends State<EnayaBrandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondary = AppColors.getTextSecondary(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return Transform.rotate(
                      angle: _controller.value * 2 * math.pi,
                      child: CustomPaint(
                        size: Size.square(widget.size),
                        painter: _BrandRingPainter(
                          trackColor: AppColors.getBorder(context),
                          arcStartColor: AppColors.headingPetrol,
                          arcEndColor: AppColors.primaryTeal,
                        ),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: EdgeInsets.all(widget.size * 0.24),
                  child: Image.asset(
                    'assets/images/enaya_icon.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.local_hospital_rounded,
                      size: 20,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.message != null && widget.message!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              widget.message!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: secondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BrandRingPainter extends CustomPainter {
  final Color trackColor;
  final Color arcStartColor;
  final Color arcEndColor;

  _BrandRingPainter({
    required this.trackColor,
    required this.arcStartColor,
    required this.arcEndColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.5;
    final rect = Offset.zero & size;
    final deflated = rect.deflate(strokeWidth / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(deflated, trackPaint);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 1.4,
        colors: [arcStartColor, arcEndColor],
      ).createShader(deflated)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(deflated, 0, math.pi * 1.15, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _BrandRingPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor ||
      oldDelegate.arcStartColor != arcStartColor ||
      oldDelegate.arcEndColor != arcEndColor;
}

/// مؤشر مصغّر أنيق بسمك رفيع (2px) خاص فقط بداخل الأزرار أثناء الإرسال
class EnayaInlineSpinner extends StatelessWidget {
  final double size;
  final Color color;

  const EnayaInlineSpinner({
    super.key,
    this.size = 18,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
