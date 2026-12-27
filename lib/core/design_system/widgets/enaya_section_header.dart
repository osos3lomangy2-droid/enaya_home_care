import 'package:flutter/material.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// عنوان قسم قياسي موحّد لجميع شاشات التطبيق (18/w700 + إجراء اختياري)
class EnayaSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EnayaSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.smd),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.pageTitle(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
