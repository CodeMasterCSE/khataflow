class LedgerItem {
  final int? id;
  final int entryId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  LedgerItem({
    this.id,
    required this.entryId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entry_id': entryId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }

  factory LedgerItem.fromMap(Map<String, dynamic> map) {
    return LedgerItem(
      id: map['id'],
      entryId: map['entry_id'],
      productName: map['product_name'],
      quantity: map['quantity'],
      unitPrice: map['unit_price']?.toDouble() ?? 0.0,
      totalPrice: map['total_price']?.toDouble() ?? 0.0,
    );
  }

  LedgerItem copyWith({
    int? id,
    int? entryId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
  }) {
    return LedgerItem(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}
