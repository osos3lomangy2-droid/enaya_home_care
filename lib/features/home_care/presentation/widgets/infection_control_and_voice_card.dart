import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';

/// Phase C Field Governance Card:
/// - Home Infection Control Checklist (Hand hygiene, Sterile gloves, Sharps box)
/// - PDPL Saudi Home Privacy Pledge
/// - Quick Voice-to-Report clinical note simulation
class InfectionControlAndVoiceCard extends StatefulWidget {
  const InfectionControlAndVoiceCard({super.key});

  @override
  State<InfectionControlAndVoiceCard> createState() => _InfectionControlAndVoiceCardState();
}

class _InfectionControlAndVoiceCardState extends State<InfectionControlAndVoiceCard> {
  bool _handHygiene = true;
  bool _sterileGloves = true;
  bool _sharpsBox = true;
  bool _pdplPledge = true;
  bool _isRecording = false;
  String _transcript = '';

  void _toggleVoiceNote() {
    setState(() {
      if (_isRecording) {
        _isRecording = false;
        _transcript = 'تقرير صوتي موثّق: المريض مستقر، تم تطبيق الغيار المعقم وإعطاء الجرعة الوريدية دون مضاعفات.';
      } else {
        _isRecording = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.clean_hands_rounded, size: 18, color: AppColors.primaryTeal),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'مكافحة العدوى + التوثيق الصوتي + تعهد PDPL',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.headingPetrol),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              FilterChip(
                label: const Text('تعقيم اليدين', style: TextStyle(fontSize: 12)),
                selected: _handHygiene,
                selectedColor: AppColors.accentEmerald.withValues(alpha: 0.2),
                onSelected: (v) => setState(() => _handHygiene = v),
              ),
              FilterChip(
                label: const Text('قفازات معقمة', style: TextStyle(fontSize: 12)),
                selected: _sterileGloves,
                selectedColor: AppColors.accentEmerald.withValues(alpha: 0.2),
                onSelected: (v) => setState(() => _sterileGloves = v),
              ),
              FilterChip(
                label: const Text('صندوق الإبر الحادة', style: TextStyle(fontSize: 12)),
                selected: _sharpsBox,
                selectedColor: AppColors.accentEmerald.withValues(alpha: 0.2),
                onSelected: (v) => setState(() => _sharpsBox = v),
              ),
              FilterChip(
                label: const Text('تعهد خصوصية المنزل PDPL', style: TextStyle(fontSize: 12)),
                selected: _pdplPledge,
                selectedColor: AppColors.primaryTeal.withValues(alpha: 0.2),
                onSelected: (v) => setState(() => _pdplPledge = v),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _toggleVoiceNote,
              style: OutlinedButton.styleFrom(
                foregroundColor: _isRecording ? AppColors.headingPetrol : AppColors.primaryTeal,
                side: BorderSide(color: _isRecording ? AppColors.headingPetrol : AppColors.primaryTeal),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              icon: Icon(_isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded, size: 18),
              label: Text(
                _isRecording ? 'إيقاف وتحويل الصوت لتقرير طبي' : 'توثيق صوتي سريع للزيارة (Voice-to-Report)',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_transcript.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.accentEmerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _transcript,
                style: const TextStyle(fontSize: 12, color: AppColors.headingPetrol),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
