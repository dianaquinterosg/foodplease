import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/restaurant.dart';
import '../models/user_session.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

abstract interface class ApiService {
  Future<UserSession> login({required String email, required String password});

  Future<List<Restaurant>> getRestaurants({required String token});

  Future<List<Product>> getProducts({
    required String token,
    required int restaurantId,
  });

  Future<FoodOrder> createOrder({
    required String token,
    required int restaurantId,
    required String deliveryAddress,
    required Map<int, int> items,
  });

  Future<List<FoodOrder>> getMyOrders({required String token});

  Future<List<FoodOrder>> getCourierOrders({required String token});

  Future<FoodOrder> updateOrderStatus({
    required String token,
    required int orderId,
    required String status,
  });
}

class HttpApiService implements ApiService {
  HttpApiService({http.Client? client, String baseUrl = apiBaseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<UserSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _send(
      method: 'POST',
      path: '/api/auth/login',
      body: {'email': email, 'password': password},
    );
    final data = _extractMap(response);
    final nestedData = _mapOrNull(data['data']);
    final source = nestedData ?? data;
    final token = (source['access_token'] ?? source['token'] ?? source['jwt'])
        ?.toString();
    final user =
        _mapOrNull(source['user']) ?? _mapOrNull(data['user']) ?? source;
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'La respuesta de inicio de sesión no contiene un token.',
      );
    }
    final session = UserSession.fromJson(user, token: token);
    if (!session.isClient && !session.isCourier) {
      throw const ApiException(
        'El usuario no tiene un rol compatible con FoodPlease.',
      );
    }
    return session;
  }

  @override
  Future<List<Restaurant>> getRestaurants({required String token}) async {
    final response = await _send(
      method: 'GET',
      path: '/api/restaurants',
      token: token,
    );
    return _extractList(
      response,
      'restaurants',
    ).map(Restaurant.fromJson).toList();
  }

  @override
  Future<List<Product>> getProducts({
    required String token,
    required int restaurantId,
  }) async {
    final response = await _send(
      method: 'GET',
      path: '/api/restaurants/$restaurantId/products',
      token: token,
    );
    return _extractList(response, 'products').map(Product.fromJson).toList();
  }

  @override
  Future<FoodOrder> createOrder({
    required String token,
    required int restaurantId,
    required String deliveryAddress,
    required Map<int, int> items,
  }) async {
    final response = await _send(
      method: 'POST',
      path: '/api/orders',
      token: token,
      successCodes: const {201},
      body: {
        'restaurant_id': restaurantId,
        'delivery_address': deliveryAddress,
        'items': items.entries
            .map((entry) => {'product_id': entry.key, 'quantity': entry.value})
            .toList(),
      },
    );
    return FoodOrder.fromJson(_extractMap(response, key: 'order'));
  }

  @override
  Future<List<FoodOrder>> getMyOrders({required String token}) async {
    final response = await _send(
      method: 'GET',
      path: '/api/orders/me',
      token: token,
    );
    return _extractList(response, 'orders').map(FoodOrder.fromJson).toList();
  }

  @override
  Future<List<FoodOrder>> getCourierOrders({required String token}) async {
    final response = await _send(
      method: 'GET',
      path: '/api/courier/orders',
      token: token,
    );
    return _extractList(response, 'orders').map(FoodOrder.fromJson).toList();
  }

  @override
  Future<FoodOrder> updateOrderStatus({
    required String token,
    required int orderId,
    required String status,
  }) async {
    final response = await _send(
      method: 'PATCH',
      path: '/api/orders/$orderId/status',
      token: token,
      body: {'status': status},
    );
    return FoodOrder.fromJson(_extractMap(response, key: 'order'));
  }

  Future<Object?> _send({
    required String method,
    required String path,
    String? token,
    Map<String, Object?>? body,
    Set<int> successCodes = const {200},
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    try {
      final encodedBody = body == null ? null : jsonEncode(body);
      final response = switch (method) {
        'GET' => await _client.get(uri, headers: headers),
        'POST' => await _client.post(uri, headers: headers, body: encodedBody),
        'PATCH' => await _client.patch(
          uri,
          headers: headers,
          body: encodedBody,
        ),
        _ => throw ArgumentError('Método HTTP no soportado: $method'),
      };

      final decoded = _decodeBody(response.body);
      if (!successCodes.contains(response.statusCode)) {
        throw ApiException(
          _extractErrorMessage(decoded),
          statusCode: response.statusCode,
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        'FoodPlease recibió una respuesta inválida del servidor.',
      );
    } on Object {
      throw const ApiException('No fue posible conectar con FoodPlease.');
    }
  }

  Object? _decodeBody(String body) {
    if (body.trim().isEmpty) return null;
    return jsonDecode(body);
  }

  String _extractErrorMessage(Object? body) {
    final data = _mapOrNull(body);
    final message = data?['message'] ?? data?['error'] ?? data?['detail'];
    if (message is String && message.trim().isNotEmpty) return message;
    if (message is Map) {
      final nested = message['message'] ?? message['detail'];
      if (nested is String && nested.trim().isNotEmpty) return nested;
    }
    return 'No fue posible completar la solicitud en FoodPlease.';
  }

  Map<String, dynamic> _extractMap(Object? value, {String? key}) {
    final map = _mapOrNull(value);
    if (map == null) {
      throw const ApiException(
        'FoodPlease recibió una respuesta inválida del servidor.',
      );
    }
    if (key != null) {
      final keyed = _mapOrNull(map[key]);
      if (keyed != null) return keyed;
    }
    final data = _mapOrNull(map['data']);
    if (data != null) {
      if (key != null) {
        final keyed = _mapOrNull(data[key]);
        if (keyed != null) return keyed;
      }
      return data;
    }
    return map;
  }

  List<Map<String, dynamic>> _extractList(Object? value, String key) {
    Object? raw = value;
    final map = _mapOrNull(value);
    if (map != null) {
      raw = map[key] ?? map['data'];
      final dataMap = _mapOrNull(raw);
      if (dataMap != null) raw = dataMap[key];
    }
    if (raw is! List) {
      throw const ApiException(
        'FoodPlease recibió una respuesta inválida del servidor.',
      );
    }
    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Map<String, dynamic>? _mapOrNull(Object? value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }
}
