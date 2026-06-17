class LedgerEntry {
  final int? id;
  final int customerId;
  final double totalAmount;
  final String paymentType; // e.g., "credit" or "paid"
  final String status;      // e.g., "pending" or "settled"
  final DateTime createdAt;

  LedgerEntry({
    this.id,
    required this.customerId,
    required this.totalAmount,
    required this.paymentType,
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'total_amount': totalAmount,
      'payment_type': paymentType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory LedgerEntry.fromMap(Map<String, dynamic> map) {
    return LedgerEntry(
      id: map['id'],
      customerId: map['customer_id'],
      totalAmount: map['total_amount']?.toDouble() ?? 0.0,
      paymentType: map['payment_type'],
      status: map['status'] ?? 'pending',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  LedgerEntry copyWith({
    int? id,
    int? customerId,
    double? totalAmount,
    String? paymentType,
    String? status,
    DateTime? createdAt,
  }) {
    return LedgerEntry(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentType: paymentType ?? this.paymentType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
