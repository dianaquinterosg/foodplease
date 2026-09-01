class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final int productId;
  final String productName;
  final int quantity;
  final int unitPrice;

  int get subtotal => unitPrice * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final product = _asMap(json['product']);
    return OrderItem(
      productId: _readInt(json['product_id'] ?? json['id'] ?? product?['id']),
      productName:
          (json['product_name'] ??
                  json['name'] ??
                  product?['name'] ??
                  'Producto')
              .toString(),
      quantity: _readInt(json['quantity']),
      unitPrice: _readInt(
        json['unit_price'] ?? json['price'] ?? product?['price'],
      ),
    );
  }
}

class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.status,
    required this.total,
    required this.deliveryAddress,
    this.restaurantAddress = '',
    this.courierName = '',
    this.customerName = 'Cliente',
    this.estimatedDelivery = '',
    this.courierFee = 0,
    this.pickupDistance = '',
    this.deliveryDistance = '',
    this.items = const [],
  });

  final int id;
  final int restaurantId;
  final String restaurantName;
  final String status;
  final int total;
  final String deliveryAddress;
  final String restaurantAddress;
  final String courierName;
  final String customerName;
  final String estimatedDelivery;
  final int courierFee;
  final String pickupDistance;
  final String deliveryDistance;
  final List<OrderItem> items;

  String get displayId => 'FP${id.toString().padLeft(4, '0')}';
  bool get isDelivered => status == 'delivered';

  FoodOrder copyWith({String? status}) {
    return FoodOrder(
      id: id,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      status: status ?? this.status,
      total: total,
      deliveryAddress: deliveryAddress,
      restaurantAddress: restaurantAddress,
      courierName: courierName,
      customerName: customerName,
      estimatedDelivery: estimatedDelivery,
      courierFee: courierFee,
      pickupDistance: pickupDistance,
      deliveryDistance: deliveryDistance,
      items: items,
    );
  }

  factory FoodOrder.fromJson(Map<String, dynamic> json) {
    final restaurant = _asMap(json['restaurant']);
    final courier = _asMap(json['courier']);
    final customer = _asMap(json['customer']);
    final rawItems = json['items'] ?? json['order_items'];
    return FoodOrder(
      id: _readInt(json['id'] ?? json['order_id']),
      restaurantId: _readInt(json['restaurant_id'] ?? restaurant?['id']),
      restaurantName:
          (json['restaurant_name'] ?? restaurant?['name'] ?? 'Restaurante')
              .toString(),
      status: (json['status'] ?? 'confirmed').toString().toLowerCase(),
      total: _readInt(json['total'] ?? json['total_amount']),
      deliveryAddress:
          (json['delivery_address'] ?? json['customer_address'] ?? '')
              .toString(),
      restaurantAddress:
          (json['restaurant_address'] ?? restaurant?['address'] ?? '')
              .toString(),
      courierName: (json['courier_name'] ?? courier?['name'] ?? '').toString(),
      customerName: (json['customer_name'] ?? customer?['name'] ?? 'Cliente')
          .toString(),
      estimatedDelivery:
          (json['estimated_delivery'] ?? json['estimated_time'] ?? '')
              .toString(),
      courierFee: _readInt(json['courier_fee'] ?? json['delivery_earnings']),
      pickupDistance: (json['pickup_distance'] ?? '').toString(),
      deliveryDistance: (json['delivery_distance'] ?? '').toString(),
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => OrderItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return double.tryParse(value?.toString() ?? '')?.round() ?? 0;
}

const orderStatusLabels = {
  'confirmed': 'Pedido confirmado',
  'preparing': 'En preparación',
  'ready': 'Listo para despacho',
  'on_the_way': 'En camino',
  'delivered': 'Entregado',
};

String orderStatusLabel(String status) {
  return orderStatusLabels[status] ?? status;
}
