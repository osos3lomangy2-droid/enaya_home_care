import '../../domain/entities/invoice_entity.dart';
import 'invoice_item_model.dart';

class InvoiceModel extends InvoiceEntity {
  const InvoiceModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.date,
    required super.serviceType,
    required super.serviceTypeLabel,
    required super.totalAmount,
    required super.taxAmount,
    required super.insuranceCoveredAmount,
    required super.patientShareAmount,
    required super.paymentState,
    required super.paymentStateLabel,
    required super.paymentMethod,
    required super.paymentMethodLabel,
    required super.paymentDate,
    required super.transactionReference,
    required super.lines,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final rawService = (json['service_type'] ?? 'consultation').toString().toLowerCase();
    final serviceType = switch (rawService) {
      'home_care' => InvoiceServiceType.homeCare,
      'lab' => InvoiceServiceType.lab,
      'radiology' => InvoiceServiceType.radiology,
      'pharmacy' => InvoiceServiceType.pharmacy,
      _ => InvoiceServiceType.consultation,
    };

    final defaultServiceLabel = switch (serviceType) {
      InvoiceServiceType.consultation => 'كشف طبي',
      InvoiceServiceType.homeCare => 'رعاية منزلية',
      InvoiceServiceType.lab => 'تحاليل مخبرية',
      InvoiceServiceType.radiology => 'أشعة وتصوير',
      InvoiceServiceType.pharmacy => 'أدوية وصيدلية',
    };

    final rawState = (json['payment_state'] ?? 'unpaid').toString().toLowerCase();
    final paymentState = switch (rawState) {
      'paid' => InvoicePaymentState.paid,
      'partially_paid' => InvoicePaymentState.partiallyPaid,
      'cancelled' => InvoicePaymentState.cancelled,
      _ => InvoicePaymentState.unpaid,
    };

    final defaultStateLabel = switch (paymentState) {
      InvoicePaymentState.unpaid => 'غير مسددة',
      InvoicePaymentState.paid => 'مسددة بالكامل',
      InvoicePaymentState.partiallyPaid => 'مسددة جزئياً',
      InvoicePaymentState.cancelled => 'ملغاة',
    };

    final rawLines = json['lines'] is List ? json['lines'] as List : const [];
    final lines = rawLines
        .whereType<Map<String, dynamic>>()
        .map(InvoiceItemModel.fromJson)
        .toList();

    return InvoiceModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse('${json['patient_id']}') ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      date: (json['date'] ?? '2026-11-26').toString(),
      serviceType: serviceType,
      serviceTypeLabel: (json['service_type_label'] ?? defaultServiceLabel).toString(),
      totalAmount: (json['total_amount'] is num)
          ? (json['total_amount'] as num).toDouble()
          : double.tryParse('${json['total_amount']}') ?? 0.0,
      taxAmount: (json['tax_amount'] is num)
          ? (json['tax_amount'] as num).toDouble()
          : double.tryParse('${json['tax_amount']}') ?? 0.0,
      insuranceCoveredAmount: (json['insurance_covered_amount'] is num)
          ? (json['insurance_covered_amount'] as num).toDouble()
          : double.tryParse('${json['insurance_covered_amount']}') ?? 0.0,
      patientShareAmount: (json['patient_share_amount'] is num)
          ? (json['patient_share_amount'] as num).toDouble()
          : double.tryParse('${json['patient_share_amount']}') ?? 0.0,
      paymentState: paymentState,
      paymentStateLabel: (json['payment_state_label'] ?? defaultStateLabel).toString(),
      paymentMethod: (json['payment_method'] ?? '').toString(),
      paymentMethodLabel: (json['payment_method_label'] ?? '').toString(),
      paymentDate: (json['payment_date'] ?? '').toString(),
      transactionReference: (json['transaction_reference'] ?? '').toString(),
      lines: lines,
    );
  }
}

