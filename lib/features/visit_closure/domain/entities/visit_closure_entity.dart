import 'package:equatable/equatable.dart';

enum VisitClosureState {
  pendingSignature,
  completedSigned,
  cancelled,
}

class VisitClosureEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String practitionerName;
  final String serviceType;
  final String visitDate;
  final String consumablesUsed;
  final String clinicalNotes;
  final String signedByName;
  final String signatureDate;
  final int satisfactionRating;
  final String patientFeedback;
  final VisitClosureState state;
  final String receiptCode;
  final bool isConfirmed;
  final String confirmationChannel;
  final String sessionOutcome;
  final String outcomeReason;
  final String paymentMethod;
  final String posRrn;
  final int remainingSessions;

  const VisitClosureEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.practitionerName,
    required this.serviceType,
    required this.visitDate,
    required this.consumablesUsed,
    required this.clinicalNotes,
    required this.signedByName,
    required this.signatureDate,
    required this.satisfactionRating,
    required this.patientFeedback,
    required this.state,
    required this.receiptCode,
    this.isConfirmed = true,
    this.confirmationChannel = 'whatsapp_auto',
    this.sessionOutcome = 'completed_ok',
    this.outcomeReason = '',
    this.paymentMethod = 'cash',
    this.posRrn = '',
    this.remainingSessions = 0,
  });

  VisitClosureEntity copyWith({
    String? signedByName,
    String? signatureDate,
    int? satisfactionRating,
    String? patientFeedback,
    String? consumablesUsed,
    String? clinicalNotes,
    VisitClosureState? state,
    String? receiptCode,
    bool? isConfirmed,
    String? confirmationChannel,
    String? sessionOutcome,
    String? outcomeReason,
    String? paymentMethod,
    String? posRrn,
    int? remainingSessions,
  }) {
    return VisitClosureEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      practitionerName: practitionerName,
      serviceType: serviceType,
      visitDate: visitDate,
      consumablesUsed: consumablesUsed ?? this.consumablesUsed,
      clinicalNotes: clinicalNotes ?? this.clinicalNotes,
      signedByName: signedByName ?? this.signedByName,
      signatureDate: signatureDate ?? this.signatureDate,
      satisfactionRating: satisfactionRating ?? this.satisfactionRating,
      patientFeedback: patientFeedback ?? this.patientFeedback,
      state: state ?? this.state,
      receiptCode: receiptCode ?? this.receiptCode,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      confirmationChannel: confirmationChannel ?? this.confirmationChannel,
      sessionOutcome: sessionOutcome ?? this.sessionOutcome,
      outcomeReason: outcomeReason ?? this.outcomeReason,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      posRrn: posRrn ?? this.posRrn,
      remainingSessions: remainingSessions ?? this.remainingSessions,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        practitionerName,
        serviceType,
        visitDate,
        consumablesUsed,
        clinicalNotes,
        signedByName,
        signatureDate,
        satisfactionRating,
        patientFeedback,
        state,
        receiptCode,
        isConfirmed,
        confirmationChannel,
        sessionOutcome,
        outcomeReason,
        paymentMethod,
        posRrn,
        remainingSessions,
      ];
}

