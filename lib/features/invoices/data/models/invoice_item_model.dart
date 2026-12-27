import '../../domain/entities/invoice_item_entity.dart';

class InvoiceItemModel extends InvoiceItemEntity {
  const InvoiceItemModel({
    required super.id,
    required super.name,
    required super.quantity,
    required super.priceUnit,
    required super.subtotal,
    required super.taxAmount,
    required super.total,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      quantity: json['quantity'] is int
          ? json['quantity'] as int
          : int.tryParse('${json['quantity']}') ?? 1,
      priceUnit: (json['price_unit'] is num)
          ? (json['price_unit'] as num).toDouble()
          : double.tryParse('${json['price_unit']}') ?? 0.0,
      subtotal: (json['subtotal'] is num)
          ? (json['subtotal'] as num).toDouble()
          : double.tryParse('${json['subtotal']}') ?? 0.0,
      taxAmount: (json['tax_amount'] is num)
          ? (json['tax_amount'] as num).toDouble()
          : double.tryParse('${json['tax_amount']}') ?? 0.0,
      total: (json['total'] is num)
          ? (json['total'] as num).toDouble()
          : double.tryParse('${json['total']}') ?? 0.0,
    );
  }
}

