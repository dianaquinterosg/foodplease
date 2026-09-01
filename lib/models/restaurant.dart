import 'product.dart';

class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
    this.products = const [],
  });

  final int id;
  final String name;
  final String category;
  final double rating;
  final String deliveryTime;
  final int deliveryFee;
  final List<Product> products;

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'];
    return Restaurant(
      id: _readInt(json['id'] ?? json['restaurant_id']),
      name: (json['name'] ?? json['restaurant_name'] ?? 'Restaurante')
          .toString(),
      category: (json['category'] ?? 'Restaurante').toString(),
      rating: _readDouble(json['rating']),
      deliveryTime:
          (json['delivery_time'] ?? json['estimated_time'] ?? 'Por confirmar')
              .toString(),
      deliveryFee: _readInt(json['delivery_fee'] ?? json['shipping_fee']),
      products: rawProducts is List
          ? rawProducts
                .whereType<Map>()
                .map(
                  (item) => Product.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return double.tryParse(value?.toString() ?? '')?.round() ?? 0;
}

double _readDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
