import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/repositories/invoices_repository.dart';
import '../datasources/invoices_remote_data_source.dart';

class InvoicesRepositoryImpl implements InvoicesRepository {
  final InvoicesRemoteDataSource remoteDataSource;

  InvoicesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<InvoiceEntity>>> getInvoices({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    try {
      final list = await remoteDataSource.getInvoices(
        patientId: patientId,
        phone: phone,
        mrn: mrn,
      );
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> payInvoice({
    required int invoiceId,
    required String invoiceName,
    required String paymentMethod,
    required double amount,
  }) async {
    try {
      final res = await remoteDataSource.payInvoice(
        invoiceId: invoiceId,
        invoiceName: invoiceName,
        paymentMethod: paymentMethod,
        amount: amount,
      );
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

