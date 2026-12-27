import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/repositories/invoices_repository.dart';
import 'invoices_state.dart';

class InvoicesCubit extends Cubit<InvoicesState> {
  final InvoicesRepository repository;

  InvoicesCubit({required this.repository}) : super(InvoicesInitial());

  Future<void> fetchInvoices({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(InvoicesLoading());
    final result = await repository.getInvoices(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(InvoicesError(failure.message)),
      (list) => emit(InvoicesLoaded(allInvoices: list)),
    );
  }

  void setFilter(InvoiceFilter filter) {
    final current = state;
    if (current is InvoicesLoaded) {
      emit(current.copyWith(
        activeFilter: filter,
        clearFeedbackMessage: true,
        clearLatestReceipt: true,
      ));
    }
  }

  Future<void> payInvoice({
    required InvoiceEntity invoice,
    required String paymentMethod,
  }) async {
    final current = state;
    if (current is! InvoicesLoaded) return;

    emit(current.copyWith(
      payingInvoiceId: invoice.id,
      clearFeedbackMessage: true,
      clearLatestReceipt: true,
    ));

    final result = await repository.payInvoice(
      invoiceId: invoice.id,
      invoiceName: invoice.name,
      paymentMethod: paymentMethod,
      amount: invoice.patientShareAmount,
    );

    result.fold(
      (failure) {
        emit(current.copyWith(
          clearPayingInvoiceId: true,
          feedbackMessage: failure.message,
        ));
      },
      (data) {
        final receipt = data['receipt'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(data['receipt'])
            : <String, dynamic>{};
        final message = (data['message'] ?? 'تم السداد بنجاح').toString();

        final methodLabel = switch (paymentMethod) {
          'mada' => 'مدى',
          'apple_pay' => 'Apple Pay',
          'card' => 'فيزا / ماستركارد',
          _ => paymentMethod,
        };

        final updatedList = current.allInvoices.map((inv) {
          if (inv.id != invoice.id) return inv;
          return inv.copyWith(
            paymentState: InvoicePaymentState.paid,
            paymentStateLabel: 'مسددة بالكامل',
            paymentMethod: paymentMethod,
            paymentMethodLabel: methodLabel,
            paymentDate: (receipt['payment_date'] ?? '').toString(),
            transactionReference: (receipt['transaction_reference'] ?? '').toString(),
          );
        }).toList();

        emit(current.copyWith(
          allInvoices: updatedList,
          clearPayingInvoiceId: true,
          latestReceipt: receipt,
          feedbackMessage: message,
        ));
      },
    );
  }

  void clearNotifications() {
    final current = state;
    if (current is InvoicesLoaded &&
        (current.feedbackMessage != null || current.latestReceipt != null)) {
      emit(current.copyWith(clearFeedbackMessage: true, clearLatestReceipt: true));
    }
  }
}

