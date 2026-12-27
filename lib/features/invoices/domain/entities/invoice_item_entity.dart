import 'package:equatable/equatable.dart';

class InvoiceItemEntity extends Equatable {
  final int id;
  final String name;
  final int quantity;
  final double priceUnit;
  final double subtotal;
  final double taxAmount;
  final double total;

  const InvoiceItemEntity({
    required this.id,
    required this.name,
    required this.quantity,
    required this.priceUnit,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        quantity,
        priceUnit,
        subtotal,
        taxAmount,
        total,
      ];
}

