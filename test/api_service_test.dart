import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:foodplease/services/api_service.dart';

void main() {
  test('login serializa credenciales y construye la sesión JWT', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/auth/login');
      expect(jsonDecode(request.body), {
        'email': 'cliente@foodplease.cl',
        'password': 'Cliente123!',
      });
      return http.Response(
        jsonEncode({
          'access_token': 'jwt-demo',
          'user': {
            'id': 1,
            'name': 'Cliente Demo',
            'email': 'cliente@foodplease.cl',
            'role': 'client',
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final api = HttpApiService(client: client);

    final session = await api.login(
      email: 'cliente@foodplease.cl',
      password: 'Cliente123!',
    );

    expect(session.token, 'jwt-demo');
    expect(session.isClient, isTrue);
  });

  test('restaurantes se solicitan con Authorization Bearer', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/restaurants');
      expect(request.headers['authorization'], 'Bearer jwt-demo');
      return http.Response(
        jsonEncode({
          'restaurants': [
            {
              'id': 1,
              'name': 'Urban Burger',
              'category': 'Hamburguesas',
              'rating': 4.8,
              'delivery_time': '25-35 min',
              'delivery_fee': 1500,
            },
          ],
        }),
        200,
      );
    });
    final api = HttpApiService(client: client);

    final restaurants = await api.getRestaurants(token: 'jwt-demo');

    expect(restaurants.single.name, 'Urban Burger');
    expect(restaurants.single.deliveryFee, 1500);
  });

  test('crear pedido no envía el total calculado localmente', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/orders');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body.containsKey('total'), isFalse);
      expect(body, {
        'restaurant_id': 1,
        'delivery_address': 'Av. Principal 1234',
        'items': [
          {'product_id': 10, 'quantity': 2},
        ],
      });
      return http.Response(
        jsonEncode({
          'order': {
            'id': 1024,
            'restaurant_id': 1,
            'restaurant_name': 'Urban Burger',
            'status': 'confirmed',
            'total': 17480,
            'delivery_address': 'Av. Principal 1234',
          },
        }),
        201,
      );
    });
    final api = HttpApiService(client: client);

    final order = await api.createOrder(
      token: 'jwt-demo',
      restaurantId: 1,
      deliveryAddress: 'Av. Principal 1234',
      items: const {10: 2},
    );

    expect(order.displayId, 'FP1024');
    expect(order.total, 17480);
  });

  test(
    'actualizar estado usa PATCH y conserva la respuesta del backend',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/orders/1024/status');
        expect(jsonDecode(request.body), {'status': 'on_the_way'});
        return http.Response(
          jsonEncode({
            'order': {
              'id': 1024,
              'restaurant_id': 1,
              'restaurant_name': 'Urban Burger',
              'status': 'on_the_way',
              'total': 14970,
              'delivery_address': 'Av. Principal 1234',
            },
          }),
          200,
        );
      });
      final api = HttpApiService(client: client);

      final order = await api.updateOrderStatus(
        token: 'jwt-demo',
        orderId: 1024,
        status: 'on_the_way',
      );

      expect(order.status, 'on_the_way');
    },
  );
}
