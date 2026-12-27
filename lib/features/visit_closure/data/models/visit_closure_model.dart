import '../../domain/entities/visit_closure_entity.dart';

class VisitClosureModel extends VisitClosureEntity {
  const VisitClosureModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.practitionerName,
    required super.serviceType,
    required super.visitDate,
    required super.consumablesUsed,
    required super.clinicalNotes,
    required super.signedByName,
    required super.signatureDate,
    required super.satisfactionRating,
    required super.patientFeedback,
    required super.state,
    required super.receiptCode,
    super.isConfirmed,
    super.confirmationChannel,
    super.sessionOutcome,
    super.outcomeReason,
    super.paymentMethod,
    super.posRrn,
    super.remainingSessions,
  });

  factory VisitClosureModel.fromJson(Map<String, dynamic> json) {
    return VisitClosureModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      practitionerName: (json['practitioner_name'] ?? '').toString(),
      serviceType: (json['service_type'] ?? '').toString(),
      visitDate: (json['visit_date'] ?? '').toString(),
      consumablesUsed: (json['consumables_used'] ?? '').toString(),
      clinicalNotes: (json['clinical_notes'] ?? '').toString(),
      signedByName: (json['signed_by_name'] ?? '').toString(),
      signatureDate: (json['signature_date'] ?? '').toString(),
      satisfactionRating: (json['satisfaction_rating'] as num?)?.toInt() ?? 5,
      patientFeedback: (json['patient_feedback'] ?? '').toString(),
      state: _parseState((json['state'] ?? 'pending_signature').toString()),
      receiptCode: (json['receipt_code'] ?? '').toString(),
      isConfirmed: json['is_confirmed'] as bool? ?? true,
      confirmationChannel: (json['confirmation_channel'] ?? 'whatsapp_auto').toString(),
      sessionOutcome: (json['session_outcome'] ?? 'completed_ok').toString(),
      outcomeReason: (json['outcome_reason'] ?? '').toString(),
      paymentMethod: (json['payment_method'] ?? 'cash').toString(),
      posRrn: (json['pos_rrn'] ?? '').toString(),
      remainingSessions: (json['remaining_sessions'] as num?)?.toInt() ?? 0,
    );
  }

  static VisitClosureState _parseState(String raw) {
    switch (raw) {
      case 'completed_signed':
        return VisitClosureState.completedSigned;
      case 'cancelled':
        return VisitClosureState.cancelled;
      default:
        return VisitClosureState.pendingSignature;
    }
  }
}

