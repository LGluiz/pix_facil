/// Item histórico de uma cobrança Pix, preservando nome e preço unitário
/// praticados no momento da geração (Regra de negócio #5).
class TransactionItemModel {
  const TransactionItemModel({
    required this.id,
    required this.transactionId,
    this.productId,
    required this.productName,
    required this.unitPriceCents,
    required this.quantity,
    required this.subtotalCents,
  });

  final String id;
  final String transactionId;
  final String? productId;
  final String productName;
  final int unitPriceCents;
  final int quantity;
  final int subtotalCents;

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    final int unitPrice = (json['unit_price_cents'] as num?)?.toInt() ?? 0;
    final int qty = (json['quantity'] as num?)?.toInt() ?? 1;
    final int subtotal =
        (json['subtotal_cents'] as num?)?.toInt() ?? (unitPrice * qty);

    return TransactionItemModel(
      id: json['id']?.toString() ?? '',
      transactionId: json['transaction_id']?.toString() ?? '',
      productId: json['product_id']?.toString(),
      productName: json['product_name']?.toString() ?? '',
      unitPriceCents: unitPrice,
      quantity: qty,
      subtotalCents: subtotal,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'product_name': productName,
      'unit_price_cents': unitPriceCents,
      'quantity': quantity,
      'subtotal_cents': subtotalCents,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionItemModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
