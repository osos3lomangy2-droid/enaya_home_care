import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/session_token_store.dart';
import '../models/invoice_model.dart';

abstract class InvoicesRemoteDataSource {
  Future<List<InvoiceModel>> getInvoices({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Map<String, dynamic>> payInvoice({
    required int invoiceId,
    required String invoiceName,
    required String paymentMethod,
    required double amount,
  });
}

class InvoicesRemoteDataSourceImpl implements InvoicesRemoteDataSource {
  final http.Client client;

  InvoicesRemoteDataSourceImpl({required this.client});

  @override
  Future<List<InvoiceModel>> getInvoices({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    final queryParams = <String, String>{};
    if (patientId != null) queryParams['patient_id'] = patientId.toString();
    if (phone != null && phone.isNotEmpty) queryParams['phone'] = phone;
    if (mrn != null && mrn.isNotEmpty) queryParams['mrn'] = mrn;

    final uri = Uri.parse(ApiEndpoints.invoices).replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safeGet(client, uri, headers: headers);
    final data = ApiErrorHandler.decodeResponse(response);

    if ((data['status'] == 'success' || data['ok'] == true) &&
        data['invoices'] is List) {
      return (data['invoices'] as List)
          .whereType<Map<String, dynamic>>()
          .map(InvoiceModel.fromJson)
          .toList();
    }
    return const [];
  }

  @override
  Future<Map<String, dynamic>> payInvoice({
    required int invoiceId,
    required String invoiceName,
    required String paymentMethod,
    required double amount,
  }) async {
    final headers = await SessionTokenStore.authHeaders();
    final response = await ApiErrorHandler.safePost(
      client,
      Uri.parse(ApiEndpoints.invoicePay),
      headers: headers,
      body: jsonEncode({
        'invoice_id': invoiceId,
        'invoice_name': invoiceName,
        'payment_method': paymentMethod,
        'amount': amount,
      }),
    );

    final data = ApiErrorHandler.decodeResponse(response);
    if (response.statusCode == 200 &&
        (data['status'] == 'success' || data['ok'] == true)) {
      return {
        'message': (data['message'] ?? 'تم سداد الفاتورة بنجاح').toString(),
        'receipt': data['receipt'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(data['receipt'])
            : <String, dynamic>{
                'invoice_id': invoiceId,
                'invoice_name': invoiceName,
                'amount': amount,
                'payment_method': paymentMethod,
              },
      };
    }

    throw ServerException(
      (data['error'] ?? data['message'] ?? 'تعذر إتمام سداد الفاتورة حالياً')
          .toString(),
    );
  }
}

