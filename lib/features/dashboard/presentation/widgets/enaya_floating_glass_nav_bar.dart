import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_glass.dart';
import '../../../../core/design_system/app_spacing.dart';

class EnayaNavItem {
  final IconData unselectedIcon;
  final IconData selectedIcon;
  final String label;

  const EnayaNavItem({
    required this.unselectedIcon,
    required this.selectedIcon,
    required this.label,
  });
}

/// شريط تنقل سفلي زجاجي عائم فاخر (Luxury Floating Glassmorphism NavBar)
/// بضبابية حقيقية وحد زجاجي ناعم وتباين عالٍ متوافق مع RTL والوضع الداكن وجميع المقاسات.
class EnayaFloatingGlassNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final List<EnayaNavItem> items;

  const EnayaFloatingGlassNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primary = AppColors.getPrimary(context);
    final secondary = AppColors.getTextSecondary(context);
    final reduceTransparency =
        MediaQuery.maybeOf(context)?.accessibleNavigation ?? false;

    final navSurface = Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: reduceTransparency
            ? AppColors.getSurface(context)
            : null,
        gradient: reduceTransparency
            ? null
            : LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: isDark
                    ? [
                        AppColors.darkSurface.withValues(alpha: 0.88),
                        const Color(0xFF0E1D21).withValues(alpha: 0.84),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.90),
                        const Color(0xFFF3F8F9).withValues(alpha: 0.82),
                      ],
              ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.headingPetrol.withValues(alpha: 0.12),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.42)
                : AppColors.headingPetrol.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.of(context).textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.12,
              ),
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = index == selectedIndex;

            return Expanded(
              child: InkWell(
                onTap: () => onItemSelected(index),
                borderRadius: BorderRadius.circular(18),
                splashColor: primary.withValues(alpha: 0.10),
                highlightColor: Colors.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primary.withValues(alpha: isDark ? 0.22 : 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                        border: isSelected
                            ? Border.all(
                                color: primary.withValues(alpha: 0.26),
                                width: 0.9,
                              )
                            : null,
                      ),
                      child: Icon(
                        isSelected ? item.selectedIcon : item.unselectedIcon,
                        size: 22,
                        color: isSelected ? primary : secondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            height: 1.2,
                            color: isSelected ? primary : secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: reduceTransparency
                ? navSurface
                : BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: AppGlass.blurSigma,
                      sigmaY: AppGlass.blurSigma,
                    ),
                    child: navSurface,
                  ),
          ),
        ),
      ),
    );
  }
}
