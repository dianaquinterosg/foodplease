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

  final String id;
  final String name;
  final String category;
  final double rating;
  final String deliveryTime;
  final int deliveryFee;
  final List<Product> products;
}
