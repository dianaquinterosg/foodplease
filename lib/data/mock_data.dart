import '../models/order.dart';
import '../models/product.dart';
import '../models/restaurant.dart';

const urbanBurgerProducts = [
  Product(
    id: 'classic-burger',
    name: 'Classic Burger',
    description: 'Carne, queso, lechuga, tomate y salsa de la casa.',
    price: 7990,
    section: 'Hamburguesas',
  ),
  Product(
    id: 'bacon-burger',
    name: 'Bacon Burger',
    description: 'Carne, queso cheddar, tocino crujiente y cebolla.',
    price: 8990,
    section: 'Hamburguesas',
  ),
  Product(
    id: 'large-fries',
    name: 'Papas grandes',
    description: 'Papas doradas con sal y salsa a elección.',
    price: 3490,
    section: 'Acompañamientos',
  ),
  Product(
    id: 'drink',
    name: 'Bebida',
    description: 'Bebida fría de 350 ml.',
    price: 1990,
    section: 'Bebidas',
  ),
];

const restaurants = [
  Restaurant(
    id: 'urban-burger',
    name: 'Urban Burger',
    category: 'Hamburguesas',
    rating: 4.8,
    deliveryTime: '25-35 min',
    deliveryFee: 1500,
    products: urbanBurgerProducts,
  ),
  Restaurant(
    id: 'bella-pizza',
    name: 'Bella Pizza',
    category: 'Pizza',
    rating: 4.6,
    deliveryTime: '30-40 min',
    deliveryFee: 1500,
  ),
  Restaurant(
    id: 'sushi-house',
    name: 'Sushi House',
    category: 'Sushi',
    rating: 4.7,
    deliveryTime: '35-45 min',
    deliveryFee: 1500,
  ),
];

const activeOrder = FoodOrder(
  id: 'FP1024',
  restaurantName: 'Urban Burger',
  status: 'En camino',
  total: 14970,
  customerAddress: 'Av. Principal 1234',
  restaurantAddress: 'Av. Central 450',
  courierName: 'Carlos',
  estimatedDelivery: '19:20 - 19:30',
);

const previousOrder = FoodOrder(
  id: 'FP1018',
  restaurantName: 'Bella Pizza',
  status: 'Entregado',
  total: 18500,
);

String formatPrice(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    final remaining = digits.length - index;
    buffer.write(digits[index]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return '\$${buffer.toString()}';
}
