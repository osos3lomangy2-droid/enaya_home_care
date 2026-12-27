import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_button.dart';
import '../../../../core/di/injection_container.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';
import '../../domain/entities/doctor_entity.dart';

class BookAppointmentScreen extends StatelessWidget {
  final PatientEntity patient;
  final bool isEmbedded;

  const BookAppointmentScreen({
    super.key,
    required this.patient,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookingCubit>()..fetchDoctors(),
      child: _BookAppointmentView(patient: patient, isEmbedded: isEmbedded),
    );
  }
}

class _BookAppointmentView extends StatefulWidget {
  final PatientEntity patient;
  final bool isEmbedded;

  const _BookAppointmentView({
    required this.patient,
    this.isEmbedded = false,
  });

  @override
  State<_BookAppointmentView> createState() => _BookAppointmentViewState();
}

class _BookAppointmentViewState extends State<_BookAppointmentView> {
  DoctorEntity? _selectedDoctor;
  List<DoctorEntity> _cachedDoctors = [];
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  final _symptomsController = TextEditingController();
  String _consultationType = 'first_visit';

  String _formatArabicDate(DateTime date) {
    const weekdays = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${weekdays[date.weekday - 1]}، ${date.day} ${months[date.month - 1]}';
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    super.dispose();
  }

  void _onBookPressed(BuildContext context) {
    if (_selectedDoctor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار الطبيب')),
      );
      return;
    }

    final appointmentDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(appointmentDateTime);

    context.read<BookingCubit>().bookAppointment(
          patientId: widget.patient.id,
          doctorId: _selectedDoctor!.id,
          appointmentDate: formattedDate,
          symptoms: _symptomsController.text.trim(),
          consultationType: _consultationType,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: widget.isEmbedded
          ? null
          : AppBar(title: const Text('حجز زيارة منزلية')),
      body: BlocConsumer<BookingCubit, BookingState>(
        listener: (context, state) {
          if (state is BookingSuccess) {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                backgroundColor: AppColors.getSurface(context),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: Lottie.asset(
                        'assets/lottie/success_check.json',
                        repeat: false,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'تم الحجز بنجاح!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  'تم تأكيد موعدك مع ${_selectedDoctor!.name}\nبتاريخ: ${DateFormat('yyyy-MM-dd – hh:mm a').format(DateTime(
                    _selectedDate.year,
                    _selectedDate.month,
                    _selectedDate.day,
                    _selectedTime.hour,
                    _selectedTime.minute,
                  ))}\nتمت جدولة الزيارة المنزلية وإرسال التأكيد لفريق التشغيل بنجاح.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                actions: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('حسناً'),
                  ),
                ],
              ),
            );
          } else if (state is BookingError) {
            if (_cachedDoctors.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.vitalCritical,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is BookingLoadingDoctors && _cachedDoctors.isEmpty) {
            return Center(
              child: SizedBox(
                width: 96,
                height: 96,
                child: Lottie.asset(
                  'assets/lottie/loading_ecg.json',
                  repeat: !Platform.environment.containsKey('FLUTTER_TEST'),
                ),
              ),
            );
          }

          if (state is BookingDoctorsLoaded && state.doctors.isNotEmpty) {
            _cachedDoctors = state.doctors;
          }

          // Deduplicate doctors by id to guarantee unique DropdownMenuItems
          final uniqueDoctors = <int, DoctorEntity>{};
          for (final doc in _cachedDoctors) {
            uniqueDoctors[doc.id] = doc;
          }
          final doctors = uniqueDoctors.values.toList();

          // Ensure _selectedDoctor is synced with the deduplicated list
          DoctorEntity? dropdownValue;
          if (_selectedDoctor != null) {
            final match = doctors.where((d) => d.id == _selectedDoctor!.id);
            if (match.isNotEmpty) {
              dropdownValue = match.first;
              _selectedDoctor = dropdownValue;
            }
          }
          if (dropdownValue == null && doctors.isNotEmpty) {
            dropdownValue = doctors.first;
            _selectedDoctor = dropdownValue;
          }

          final isSubmitting = state is BookingSubmitting;

          return SingleChildScrollView(
            padding: AppSpacing.paddingPage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('اختر الطبيب / التخصص', style: AppTypography.heading3),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.getSurface(context),
                    border: Border.all(color: AppColors.getBorder(context), width: 1.0),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: doctors.isEmpty
                      ? InkWell(
                          onTap: () {
                            context.read<BookingCubit>().fetchDoctors();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Icon(Icons.medical_services_outlined, color: AppColors.getPrimary(context), size: 20),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                child: Text(
                                  state is BookingLoadingDoctors
                                      ? 'جاري تحميل قائمة الأطباء...'
                                      : (state is BookingError
                                          ? 'تعذر تحميل الأطباء، اضغط لإعادة المحاولة'
                                          : 'اختر الطبيب المعالج أو التخصص المطلوب'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: state is BookingError
                                        ? AppColors.getStatusColor(context, 'warning')
                                        : AppColors.getTextSecondary(context),
                                  ),
                                ),
                                ),
                                Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.getTextSecondary(context)),
                              ],
                            ),
                          ),
                        )
                      : DropdownButtonHideUnderline(
                          child: DropdownButton<DoctorEntity>(
                            isExpanded: true,
                            value: dropdownValue,
                            icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.getPrimary(context)),
                            items: doctors.map((doc) {
                              return DropdownMenuItem<DoctorEntity>(
                                value: doc,
                                child: Row(
                                  children: [
                                    Icon(Icons.person_rounded, size: 18, color: AppColors.getPrimary(context)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${doc.name} (${doc.specializationLabel}) – ${doc.consultationFee.toInt()} ر.س',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.getTextPrimary(context),
                                        ),
                                        maxLines: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedDoctor = val);
                              }
                            },
                          ),
                        ),
                ),

                const SizedBox(height: AppSpacing.lg),

                const Text('تاريخ ووقت الكشف', style: AppTypography.heading3),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 60)),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_rounded,
                            color: AppColors.primaryTeal),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _formatArabicDate(_selectedDate),
                            style: AppTypography.bodyLarge,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          side: BorderSide(color: AppColors.getBorder(context)),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime,
                          );
                          if (picked != null) {
                            setState(() => _selectedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded,
                            color: AppColors.primaryTeal),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${_selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod}:${_selectedTime.minute.toString().padLeft(2, '0')} ${_selectedTime.period == DayPeriod.am ? 'صباحاً' : 'مساءً'}',
                            style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          side: BorderSide(color: AppColors.getBorder(context)),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                const Text('نوع الكشف', style: AppTypography.heading3),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'first_visit', label: FittedBox(fit: BoxFit.scaleDown, child: Text('كشف أول'))),
                    ButtonSegment(value: 'followup', label: FittedBox(fit: BoxFit.scaleDown, child: Text('متابعة'))),
                    ButtonSegment(value: 'consultation', label: FittedBox(fit: BoxFit.scaleDown, child: Text('استشارة'))),
                  ],
                  selected: {_consultationType},
                  onSelectionChanged: (set) {
                    setState(() => _consultationType = set.first);
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                const Text('الشكوى الطبية والأعراض', style: AppTypography.heading3),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildQuickReasonChip(Icons.medical_services_rounded, 'متابعة دورية وفحوصات'),
                    _buildQuickReasonChip(Icons.medication_rounded, 'تجديد وصفة علاجية'),
                    _buildQuickReasonChip(Icons.healing_rounded, 'آلام مفاصل وعظام'),
                    _buildQuickReasonChip(Icons.favorite_rounded, 'اضطراب ضغط وتنفس'),
                    _buildQuickReasonChip(Icons.assignment_rounded, 'استشارة خطة رعاية'),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _symptomsController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'أو اكتب باختصار ما تشعر به أو سبب الزيارة...',
                    filled: true,
                    fillColor: AppColors.getSurface(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: BorderSide(color: AppColors.getBorder(context)),
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                EnayaButton(
                  text: 'تأكيد حجز الموعد',
                  isLoading: isSubmitting,
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: isSubmitting ? null : () => _onBookPressed(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickReasonChip(IconData icon, String label) {
    final isSelected = _symptomsController.text.contains(label);
    return InkWell(
      onTap: () {
        setState(() {
          final currentText = _symptomsController.text.trim();
          if (isSelected) {
            final updated = currentText
                .replaceAll(label, '')
                .replaceAll(' -  - ', ' - ')
                .replaceAll(RegExp(r'^\s*[-،,\s]+'), '')
                .replaceAll(RegExp(r'[-،,\s]+$'), '')
                .trim();
            _symptomsController.text = updated;
          } else {
            if (currentText.isEmpty) {
              _symptomsController.text = label;
            } else {
              _symptomsController.text = '$currentText - $label';
            }
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.getPrimaryLight(context)
              : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primaryTeal : AppColors.getTextPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
