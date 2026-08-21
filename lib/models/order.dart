class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.restaurantName,
    required this.status,
    required this.total,
    this.customerAddress = '',
    this.restaurantAddress = '',
    this.courierName = '',
    this.estimatedDelivery = '',
  });

  final String id;
  final String restaurantName;
  final String status;
  final int total;
  final String customerAddress;
  final String restaurantAddress;
  final String courierName;
  final String estimatedDelivery;
}
