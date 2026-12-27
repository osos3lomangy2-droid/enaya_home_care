import '../../../core/design_system/app_colors.dart';
import 'package:flutter/material.dart';
import '../app_spacing.dart';

/// تأثير وميض التحميل المخصص لالعالمية للرعاية المنزلية (Shimmer Skeleton)
/// - تأثير انسيابي ناعم بدون اعتماديات خارجية
/// - يراعي إمكانية الوصول: يعطل الحركة تلقائياً إذا اختار المستخدم Reduce Motion
/// - يتكيف مع الوضعين الفاتح والداكن
class EnayaShimmer extends StatefulWidget {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  const EnayaShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1400),
  });

  /// قالب هيكلي لمربع أو شريط نصي
  static Widget box({
    Key? key,
    double? width,
    double? height,
    double radius = AppSpacing.radiusSm,
    EdgeInsetsGeometry? margin,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return EnayaShimmer(
      key: key,
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height ?? 16,
        margin: margin,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  /// قالب هيكلي لبطاقة كاملة
  static Widget card({
    Key? key,
    double height = 110.0,
    double radius = AppSpacing.radiusLg,
    EdgeInsetsGeometry? margin,
  }) {
    return EnayaShimmer(
      key: key,
      child: Container(
        height: height,
        margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
        padding: AppSpacing.paddingCard,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(
              width: 140,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
            ),
            Container(
              width: double.infinity,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
            ),
            Container(
              width: 90,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// قالب هيكلي لعنصر في قائمة (مثل موعد أو فاتورة)
  static Widget listItem({
    Key? key,
    EdgeInsetsGeometry? margin,
  }) {
    return EnayaShimmer(
      key: key,
      child: Container(
        margin: margin ?? const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 160,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 100,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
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

  /// قالب هيكلي لشارة المؤشرات الحيوية
  static Widget vital({
    Key? key,
    EdgeInsetsGeometry? margin,
  }) {
    return EnayaShimmer(
      key: key,
      child: Container(
        width: 140,
        height: 72,
        margin: margin ?? const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }

  @override
  State<EnayaShimmer> createState() => _EnayaShimmerState();
}

class _EnayaShimmerState extends State<EnayaShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final defaultBaseColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurfaceHigh;
    final defaultHighlightColor = isDark
        ? AppColors.darkBorder
        : AppColors.lightBackground;

    final effectiveBase = widget.baseColor ?? defaultBaseColor;
    final effectiveHighlight = widget.highlightColor ?? defaultHighlightColor;

    if (disableAnimations) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(effectiveBase, BlendMode.srcIn),
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final double percent = _controller.value;
            // تدرج انسيابي متزن بزاوية خفيفة
            return LinearGradient(
              begin: const Alignment(-1.0, -0.3),
              end: const Alignment(1.0, 0.3),
              stops: [
                (percent - 0.3).clamp(0.0, 1.0),
                percent.clamp(0.0, 1.0),
                (percent + 0.3).clamp(0.0, 1.0),
              ],
              colors: [
                effectiveBase,
                effectiveHighlight,
                effectiveBase,
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}
