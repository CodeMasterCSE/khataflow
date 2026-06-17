class Customer {
  final int? id;
  final String name;
  final String phone;
  final double totalDue;
  final DateTime createdAt;

  Customer({
    this.id,
    required this.name,
    required this.phone,
    this.totalDue = 0.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'total_due': totalDue,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      totalDue: map['total_due']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    double? totalDue,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      totalDue: totalDue ?? this.totalDue,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
