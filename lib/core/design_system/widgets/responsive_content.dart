import 'package:flutter/material.dart';

/// يحدّ عرض المحتوى على التابلت والويب للحفاظ على تناسق القراءة والهدوء البصري
/// بينما يترك العرض كاملاً على الجوال.
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = 720,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
