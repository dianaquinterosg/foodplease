import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:foodplease/main.dart';
import 'package:foodplease/models/order.dart';
import 'package:foodplease/models/product.dart';
import 'package:foodplease/models/restaurant.dart';
import 'package:foodplease/models/user_session.dart';
import 'package:foodplease/services/api_service.dart';

const fakeRestaurant = Restaurant(
  id: 1,
  name: 'Urban Burger',
  category: 'Hamburguesas',
  rating: 4.8,
  deliveryTime: '25-35 min',
  deliveryFee: 1500,
);

const fakeProducts = [
  Product(
    id: 1,
    name: 'Classic Burger',
    description: 'Carne, queso y salsa de la casa.',
    price: 7990,
    section: 'Hamburguesas',
  ),
  Product(
    id: 2,
    name: 'Papas grandes',
    description: 'Papas doradas.',
    price: 3490,
    section: 'Acompañamientos',
  ),
];

const fakeOrder = FoodOrder(
  id: 1024,
  restaurantId: 1,
  restaurantName: 'Urban Burger',
  status: 'confirmed',
  total: 9490,
  deliveryAddress: 'Av. Principal 1234',
  restaurantAddress: 'Av. Central 450',
  courierName: 'Carlos',
  customerName: 'Cliente Demo',
  estimatedDelivery: '19:20 - 19:30',
  courierFee: 3200,
  pickupDistance: '1.2 km',
  deliveryDistance: '3.6 km',
);

class FakeApiService implements ApiService {
  List<Restaurant> restaurants = const [fakeRestaurant];
  List<Product> products = fakeProducts;
  List<FoodOrder> clientOrders = const [fakeOrder];
  List<FoodOrder> courierOrders = const [fakeOrder];
  bool orderCreated = false;
  final List<String> updatedStatuses = [];

  @override
  Future<UserSession> login({
    required String email,
    required String password,
  }) async {
    final isCourier = email.startsWith('repartidor');
    return UserSession(
      token: 'fake-token',
      userId: isCourier ? 2 : 1,
      name: isCourier ? 'Carlos' : 'Cliente Demo',
      email: email,
      role: isCourier ? 'courier' : 'client',
    );
  }

  @override
  Future<List<Restaurant>> getRestaurants({required String token}) async {
    return restaurants;
  }

  @override
  Future<List<Product>> getProducts({
    required String token,
    required int restaurantId,
  }) async {
    return products;
  }

  @override
  Future<FoodOrder> createOrder({
    required String token,
    required int restaurantId,
    required String deliveryAddress,
    required Map<int, int> items,
  }) async {
    orderCreated = true;
    return fakeOrder;
  }

  @override
  Future<List<FoodOrder>> getMyOrders({required String token}) async {
    return clientOrders;
  }

  @override
  Future<List<FoodOrder>> getCourierOrders({required String token}) async {
    return courierOrders;
  }

  @override
  Future<FoodOrder> updateOrderStatus({
    required String token,
    required int orderId,
    required String status,
  }) async {
    updatedStatuses.add(status);
    final updated = fakeOrder.copyWith(status: status);
    courierOrders = [updated];
    return updated;
  }
}

void main() {
  Future<void> useMobileViewport(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  Future<void> login(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    await tester.enterText(find.byKey(const Key('email-field')), email);
    await tester.enterText(find.byKey(const Key('password-field')), password);
    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();
  }

  testWidgets('LoginScreen se muestra al iniciar', (tester) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(FoodPleaseApp(apiService: FakeApiService()));

    expect(find.text('FoodPlease'), findsOneWidget);
    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('login cliente exitoso navega al flujo cliente', (tester) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(FoodPleaseApp(apiService: FakeApiService()));

    await login(
      tester,
      email: 'cliente@foodplease.cl',
      password: 'Cliente123!',
    );

    expect(find.text('¿Qué quieres comer hoy?'), findsOneWidget);
    expect(find.text('Restaurantes populares'), findsOneWidget);
  });

  testWidgets('login repartidor exitoso navega al flujo repartidor', (
    tester,
  ) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(FoodPleaseApp(apiService: FakeApiService()));

    await login(
      tester,
      email: 'repartidor@foodplease.cl',
      password: 'Repartidor123!',
    );

    expect(find.text('Hola, Carlos 🛵'), findsOneWidget);
    expect(find.text('Pedidos disponibles'), findsOneWidget);
  });

  testWidgets('cliente muestra restaurantes del servicio falso', (
    tester,
  ) async {
    await useMobileViewport(tester);
    final api = FakeApiService();
    await tester.pumpWidget(FoodPleaseApp(apiService: api));

    await login(
      tester,
      email: 'cliente@foodplease.cl',
      password: 'Cliente123!',
    );

    expect(find.text('Urban Burger'), findsOneWidget);
    expect(find.text('25-35 min'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
  });

  testWidgets('cliente crea un pedido usando el servicio falso', (
    tester,
  ) async {
    await useMobileViewport(tester);
    final api = FakeApiService();
    await tester.pumpWidget(FoodPleaseApp(apiService: api));

    await login(
      tester,
      email: 'cliente@foodplease.cl',
      password: 'Cliente123!',
    );
    await tester.ensureVisible(find.text('Urban Burger'));
    await tester.tap(find.text('Urban Burger'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('view-order-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-order-button')));
    await tester.pumpAndSettle();

    expect(api.orderCreated, isTrue);
    expect(find.text('Tu pedido fue confirmado'), findsOneWidget);
    expect(find.text('Seguimiento simulado'), findsOneWidget);
  });

  testWidgets('repartidor actualiza el pedido mediante el servicio falso', (
    tester,
  ) async {
    await useMobileViewport(tester);
    final api = FakeApiService();
    await tester.pumpWidget(FoodPleaseApp(apiService: api));

    await login(
      tester,
      email: 'repartidor@foodplease.cl',
      password: 'Repartidor123!',
    );
    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Marcar listo para despacho'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar entrega'), findsOneWidget);

    await tester.tap(find.text('Iniciar entrega'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmar entrega'), findsOneWidget);

    await tester.tap(find.text('Confirmar entrega'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido entregado'), findsOneWidget);
    expect(api.updatedStatuses, ['ready', 'on_the_way', 'delivered']);
  });
}
