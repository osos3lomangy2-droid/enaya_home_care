import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';

class HomeCareScheduleResult {
  final DateTime date;
  final String dateLabel;
  final String timeSlot;
  final String genderPreference; // 'female', 'male', 'any'
  final String genderPreferenceLabel;

  HomeCareScheduleResult({
    required this.date,
    required this.dateLabel,
    required this.timeSlot,
    required this.genderPreference,
    required this.genderPreferenceLabel,
  });
}

class HomeCareDatetimeSheet extends StatefulWidget {
  final DateTime? initialDate;
  final String? initialTimeSlot;
  final String? initialGender;

  const HomeCareDatetimeSheet({
    super.key,
    this.initialDate,
    this.initialTimeSlot,
    this.initialGender,
  });

  static Future<HomeCareScheduleResult?> show(BuildContext context, {
    DateTime? initialDate,
    String? initialTimeSlot,
    String? initialGender,
  }) {
    return showModalBottomSheet<HomeCareScheduleResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HomeCareDatetimeSheet(
        initialDate: initialDate,
        initialTimeSlot: initialTimeSlot,
        initialGender: initialGender,
      ),
    );
  }

  @override
  State<HomeCareDatetimeSheet> createState() => _HomeCareDatetimeSheetState();
}

class _HomeCareDatetimeSheetState extends State<HomeCareDatetimeSheet> {
  late int _selectedDateIndex;
  late String _selectedTimeSlot;
  late String _selectedGender;

  final List<DateTime> _availableDates = List.generate(7, (index) {
    return DateTime.now().add(Duration(days: index));
  });

  final List<String> _morningSlots = [
    '09:00 ص - 10:30 ص',
    '10:30 ص - 12:00 م',
  ];

  final List<String> _afternoonSlots = [
    '01:00 م - 02:30 م',
    '02:30 م - 04:00 م',
  ];

  final List<String> _eveningSlots = [
    '05:00 م - 06:30 م',
    '06:30 م - 08:00 م',
    '08:00 م - 09:30 م',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDateIndex = 0;
    _selectedTimeSlot = widget.initialTimeSlot ?? _morningSlots.first;
    _selectedGender = widget.initialGender ?? 'female';
  }

  String _formatDayName(DateTime dt, int index) {
    if (index == 0) return 'اليوم';
    if (index == 1) return 'غداً';
    const days = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد'
    ];
    return days[dt.weekday - 1];
  }

  String _genderLabel(String code) {
    switch (code) {
      case 'female':
        return 'كادر نسائي (أخصائية / ممرضة)';
      case 'male':
        return 'كادر رجالي (أخصائي / ممرض)';
      default:
        return 'أي كادر متاح (الأسرع وصولاً)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final surfaceColor = AppColors.getSurface(context);
    final headingColor = AppColors.getHeading(context);
    final selectedDate = _availableDates[_selectedDateIndex];

    return Container(
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.lg,
        start: AppSpacing.lg,
        end: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.getBorder(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.event_available_rounded,
                          color: AppColors.primaryTeal, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'تحديد موعد وتفضيل الكادر',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: headingColor,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 24),

            // 1. Choose Date
            Text(
              'اختر يوم الزيارة:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _availableDates.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final dt = _availableDates[idx];
                  final isSelected = _selectedDateIndex == idx;
                  return InkWell(
                    onTap: () => setState(() => _selectedDateIndex = idx),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 76,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryTeal
                            : AppColors.getSurface(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryTeal
                              : AppColors.getBorder(context),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatDayName(dt, idx),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.getTextPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${dt.day}/${dt.month}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // 2. Staff Gender Preference
            Text(
              'تفضيل جنس الكادر الطبي:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildGenderOption(
                    code: 'female',
                    title: 'طبيبة / ممرضة',
                    icon: Icons.female_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildGenderOption(
                    code: 'male',
                    title: 'طبيب / ممرض',
                    icon: Icons.male_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildGenderOption(
                    code: 'any',
                    title: 'أي كادر متاح',
                    icon: Icons.people_outline_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // 3. Time Slots
            Text(
              'الفترة الزمنية المفضلة للزيارة:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 10),

            _buildSlotSection('الفترة الصباحية (09:00 ص - 12:00 م)', _morningSlots),
            _buildSlotSection('فترة الظهيرة (01:00 م - 04:00 م)', _afternoonSlots),
            _buildSlotSection('الفترة المسائية (05:00 م - 09:30 م)', _eveningSlots),

            const SizedBox(height: AppSpacing.xl),

            // Confirm Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 1,
              ),
              onPressed: () {
                final dayLabel = _formatDayName(selectedDate, _selectedDateIndex);
                final dateFormatted =
                    '$dayLabel (${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')})';

                Navigator.pop(
                  context,
                  HomeCareScheduleResult(
                    date: selectedDate,
                    dateLabel: dateFormatted,
                    timeSlot: _selectedTimeSlot,
                    genderPreference: _selectedGender,
                    genderPreferenceLabel: _genderLabel(_selectedGender),
                  ),
                );
              },
              child: const Text(
                'تأكيد الموعد والكادر',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption({
    required String code,
    required String title,
    required IconData icon,
  }) {
    final isSelected = _selectedGender == code;
    return InkWell(
      onTap: () => setState(() => _selectedGender = code),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.getPrimaryLight(context)
              : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primaryTeal : AppColors.getTextPrimary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotSection(String title, List<String> slots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: slots.map((slot) {
            final isSelected = _selectedTimeSlot == slot;
            return ChoiceChip(
              label: Text(slot),
              selected: isSelected,
              selectedColor: AppColors.primaryTeal,
              backgroundColor: AppColors.getSurface(context),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.getTextPrimary(context),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => setState(() => _selectedTimeSlot = slot),
            );
          }).toList(),
        ),
      ],
    );
  }
}
