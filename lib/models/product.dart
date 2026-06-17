class Product {
  final int? id;
  final String name;
  final double price;
  final String aliases;

  Product({
    this.id,
    required this.name,
    required this.price,
    this.aliases = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'aliases': aliases,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price']?.toDouble() ?? 0.0,
      aliases: map['aliases'] ?? '',
    );
  }

  Product copyWith({
    int? id,
    String? name,
    double? price,
    String? aliases,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      aliases: aliases ?? this.aliases,
    );
  }
}
