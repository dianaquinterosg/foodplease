class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.section,
  });

  final int id;
  final String name;
  final String description;
  final int price;
  final String section;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _readInt(json['id'] ?? json['product_id']),
      name: (json['name'] ?? json['product_name'] ?? 'Producto').toString(),
      description: (json['description'] ?? '').toString(),
      price: _readInt(json['price'] ?? json['unit_price']),
      section: (json['section'] ?? json['category'] ?? 'Menú').toString(),
    );
  }
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return double.tryParse(value?.toString() ?? '')?.round() ?? 0;
}
