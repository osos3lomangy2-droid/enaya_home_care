import 'package:equatable/equatable.dart';
import '../../domain/entities/invoice_entity.dart';

enum InvoiceFilter { all, unpaid, paid }

abstract class InvoicesState extends Equatable {
  const InvoicesState();

  @override
  List<Object?> get props => [];
}

class InvoicesInitial extends InvoicesState {}

class InvoicesLoading extends InvoicesState {}

class InvoicesLoaded extends InvoicesState {
  final List<InvoiceEntity> allInvoices;
  final InvoiceFilter activeFilter;
  final int? payingInvoiceId;
  final Map<String, dynamic>? latestReceipt;
  final String? feedbackMessage;

  const InvoicesLoaded({
    required this.allInvoices,
    this.activeFilter = InvoiceFilter.all,
    this.payingInvoiceId,
    this.latestReceipt,
    this.feedbackMessage,
  });

  double get totalUnpaidAmount {
    return allInvoices
        .where((inv) => inv.isUnpaid)
        .fold(0.0, (sum, inv) => sum + inv.patientShareAmount);
  }

  InvoiceEntity? get firstUnpaidInvoice {
    for (final inv in allInvoices) {
      if (inv.isUnpaid) return inv;
    }
    return null;
  }

  List<InvoiceEntity> get filteredInvoices {
    return switch (activeFilter) {
      InvoiceFilter.all => allInvoices,
      InvoiceFilter.unpaid => allInvoices.where((inv) => inv.isUnpaid).toList(),
      InvoiceFilter.paid =>
        allInvoices.where((inv) => inv.paymentState == InvoicePaymentState.paid).toList(),
    };
  }

  InvoicesLoaded copyWith({
    List<InvoiceEntity>? allInvoices,
    InvoiceFilter? activeFilter,
    int? payingInvoiceId,
    bool clearPayingInvoiceId = false,
    Map<String, dynamic>? latestReceipt,
    bool clearLatestReceipt = false,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return InvoicesLoaded(
      allInvoices: allInvoices ?? this.allInvoices,
      activeFilter: activeFilter ?? this.activeFilter,
      payingInvoiceId: clearPayingInvoiceId ? null : (payingInvoiceId ?? this.payingInvoiceId),
      latestReceipt: clearLatestReceipt ? null : (latestReceipt ?? this.latestReceipt),
      feedbackMessage: clearFeedbackMessage ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        allInvoices,
        activeFilter,
        payingInvoiceId,
        latestReceipt,
        feedbackMessage,
      ];
}

class InvoicesError extends InvoicesState {
  final String message;

  const InvoicesError(this.message);

  @override
  List<Object?> get props => [message];
}

