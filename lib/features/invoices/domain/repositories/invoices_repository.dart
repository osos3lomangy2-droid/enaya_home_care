import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/invoice_entity.dart';

abstract class InvoicesRepository {
  Future<Either<Failure, List<InvoiceEntity>>> getInvoices({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Either<Failure, Map<String, dynamic>>> payInvoice({
    required int invoiceId,
    required String invoiceName,
    required String paymentMethod,
    required double amount,
  });
}

