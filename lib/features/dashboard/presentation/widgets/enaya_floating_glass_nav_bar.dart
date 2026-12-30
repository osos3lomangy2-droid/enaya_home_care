import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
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

/// شريط تنقل سفلي طبي هادئ وعالي التباين متوافق مع DESIGN_SYSTEM.md
/// - خلفية بيضاء صافية #FFFFFF بحد علوي 1px #E6E9EC (بدون ضبابية أو ظلال ثقيلة)
/// - تباين عالٍ (#0C505B للنشط و #526065 لغير النشط) وأهداف لمس >= 48px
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
    final activeColor =
        isDark ? AppColors.primaryTealDark : AppColors.headingPetrol;
    final inactiveColor = AppColors.getTextSecondary(context);
    final borderColor = AppColors.getBorder(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.getCardBg(context),
        border: Border(
          top: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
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
                    splashColor: activeColor.withValues(alpha: 0.08),
                    highlightColor: Colors.transparent,
                    child: SizedBox(
                      height: 64,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? activeColor.withValues(
                                      alpha: isDark ? 0.20 : 0.10,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusFull,
                              ),
                            ),
                            child: Icon(
                              isSelected
                                  ? item.selectedIcon
                                  : item.unselectedIcon,
                              size: 22,
                              color: isSelected ? activeColor : inactiveColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? activeColor : inactiveColor,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
