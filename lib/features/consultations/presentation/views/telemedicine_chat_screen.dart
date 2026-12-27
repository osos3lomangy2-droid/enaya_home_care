import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/consultation_entity.dart';
import '../../domain/entities/consultation_message_entity.dart';
import '../cubit/consultations_cubit.dart';
import '../cubit/consultations_state.dart';

class TelemedicineChatScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;

  const TelemedicineChatScreen({
    super.key,
    this.patientId = 101,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
  });

  @override
  Widget build(BuildContext context) {
    final resolvedName = patientName.trim().isNotEmpty ? patientName : 'عبدالرحمن الشهري';
    final resolvedMrn = patientMrn.trim().isNotEmpty ? patientMrn : 'MRN-2026-9021';

    return BlocProvider(
      create: (_) => sl<ConsultationsCubit>()
        ..fetchConsultations(
          patientId: patientId,
          mrn: resolvedMrn,
        ),
      child: _TelemedicineChatView(
        patientName: resolvedName,
        patientMrn: resolvedMrn,
      ),
    );
  }
}

class _TelemedicineChatView extends StatefulWidget {
  final String patientName;
  final String patientMrn;

  const _TelemedicineChatView({
    required this.patientName,
    required this.patientMrn,
  });

  @override
  State<_TelemedicineChatView> createState() => _TelemedicineChatViewState();
}

class _TelemedicineChatViewState extends State<_TelemedicineChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<String> _quickInquiries = [
    'استفسار عن جرعة الدواء',
    'إرسال قراءة الضغط اليومية',
    'طلب مراجعة التقرير المخبري',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendCurrentMessage(BuildContext context) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    context.read<ConsultationsCubit>().sendMessage(
          content: text,
          senderName: widget.patientName,
        );
  }

  Future<void> _joinVideoCall(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      try {
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) return;
      } catch (_) {}
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'جاري فتح غرفة الاستشارة المرئية الآمنة مع الطبيب...',
            style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
          ),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'الاستشارة الطبية عن بعد',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.getSurface(context),
        foregroundColor: AppColors.getHeading(context),
      ),
      body: BlocConsumer<ConsultationsCubit, ConsultationsState>(
        listener: (context, state) {
          if (state is ConsultationsLoaded && state.feedbackMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.feedbackMessage!,
                  style: const TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                ),
                backgroundColor: AppColors.vitalCritical,
              ),
            );
            context.read<ConsultationsCubit>().clearFeedback();
          }
        },
        builder: (context, state) {
          if (state is ConsultationsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ConsultationsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.vitalCritical,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        color: AppColors.getTextSecondary(context),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context
                          .read<ConsultationsCubit>()
                          .fetchConsultations(mrn: widget.patientMrn),
                      child: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is ConsultationsLoaded) {
            final cns = state.activeConsultation;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildPatientIdentityBar(context),
                        const SizedBox(height: AppSpacing.sm),
                        _buildDoctorCard(context, cns),
                        if (cns.meetingLink.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _buildVideoCallBanner(context, cns),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        ...cns.messages.map((msg) => _buildMessageBubble(context, msg)),
                      ],
                    ),
                  ),
                ),
                _buildInputArea(context, isSending: state.isSending),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPatientIdentityBar(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              const Icon(Icons.person_outline_rounded, size: 18, color: AppColors.primaryTeal),
              Text(
                widget.patientName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.getPrimaryLight(context),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              widget.patientMrn,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(BuildContext context, ConsultationEntity cns) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medical_services_rounded,
              color: AppColors.primaryTeal,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      cns.doctorName,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.vitalNormal.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'متصل الآن',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.vitalNormal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  cns.doctorSpecialty,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCallBanner(BuildContext context, ConsultationEntity cns) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.headingPetrol,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'غرفة الاستشارة المرئية نشطة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      cns.name,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryTeal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: () => _joinVideoCall(context, cns.meetingLink),
            icon: const Icon(Icons.video_call_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'انضمام للمكالمة المرئية',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, ConsultationMessageEntity msg) {
    if (msg.senderType == MessageSenderType.system) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.getPrimaryLight(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            msg.content,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ),
      );
    }

    final isPatient = msg.senderType == MessageSenderType.patient;
    final bubbleColor = isPatient ? AppColors.primaryTeal : AppColors.getSurface(context);
    final textColor = isPatient ? Colors.white : AppColors.getTextPrimary(context);
    final metaColor = isPatient ? Colors.white70 : AppColors.getTextSecondary(context);

    return Align(
      alignment: isPatient ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(14),
          border: isPatient ? null : Border.all(color: AppColors.getBorder(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 2,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  msg.senderName,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: metaColor,
                  ),
                ),
                Text(
                  msg.timestamp,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 12,
                    color: metaColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              msg.content,
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 14,
                height: 1.4,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(BuildContext context, {required bool isSending}) {
    return Container(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        border: Border(top: BorderSide(color: AppColors.getBorder(context))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _quickInquiries.map((prompt) {
              return ActionChip(
                backgroundColor: AppColors.getPrimaryLight(context),
                side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
                label: Text(
                  prompt,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTeal,
                  ),
                ),
                onPressed: () {
                  _messageController.text = prompt;
                  _messageController.selection = TextSelection.fromPosition(
                    TextPosition(offset: prompt.length),
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالتك للطبيب المعالج...',
                    hintStyle: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                    filled: true,
                    fillColor: AppColors.getBackground(context),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.getBorder(context)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isSending ? null : () => _sendCurrentMessage(context),
                child: isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

