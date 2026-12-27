import 'package:equatable/equatable.dart';
import 'invoice_item_entity.dart';

enum InvoicePaymentState { unpaid, paid, partiallyPaid, cancelled }

enum InvoiceServiceType { consultation, homeCare, lab, radiology, pharmacy }

class InvoiceEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String date;
  final InvoiceServiceType serviceType;
  final String serviceTypeLabel;
  final double totalAmount;
  final double taxAmount;
  final double insuranceCoveredAmount;
  final double patientShareAmount;
  final InvoicePaymentState paymentState;
  final String paymentStateLabel;
  final String paymentMethod;
  final String paymentMethodLabel;
  final String paymentDate;
  final String transactionReference;
  final List<InvoiceItemEntity> lines;

  const InvoiceEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.date,
    required this.serviceType,
    required this.serviceTypeLabel,
    required this.totalAmount,
    required this.taxAmount,
    required this.insuranceCoveredAmount,
    required this.patientShareAmount,
    required this.paymentState,
    required this.paymentStateLabel,
    required this.paymentMethod,
    required this.paymentMethodLabel,
    required this.paymentDate,
    required this.transactionReference,
    required this.lines,
  });

  bool get isUnpaid =>
      paymentState == InvoicePaymentState.unpaid ||
      paymentState == InvoicePaymentState.partiallyPaid;

  InvoiceEntity copyWith({
    InvoicePaymentState? paymentState,
    String? paymentStateLabel,
    String? paymentMethod,
    String? paymentMethodLabel,
    String? paymentDate,
    String? transactionReference,
  }) {
    return InvoiceEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      date: date,
      serviceType: serviceType,
      serviceTypeLabel: serviceTypeLabel,
      totalAmount: totalAmount,
      taxAmount: taxAmount,
      insuranceCoveredAmount: insuranceCoveredAmount,
      patientShareAmount: patientShareAmount,
      paymentState: paymentState ?? this.paymentState,
      paymentStateLabel: paymentStateLabel ?? this.paymentStateLabel,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentMethodLabel: paymentMethodLabel ?? this.paymentMethodLabel,
      paymentDate: paymentDate ?? this.paymentDate,
      transactionReference: transactionReference ?? this.transactionReference,
      lines: lines,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        date,
        serviceType,
        serviceTypeLabel,
        totalAmount,
        taxAmount,
        insuranceCoveredAmount,
        patientShareAmount,
        paymentState,
        paymentStateLabel,
        paymentMethod,
        paymentMethodLabel,
        paymentDate,
        transactionReference,
        lines,
      ];
}

