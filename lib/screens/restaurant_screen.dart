import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/restaurant.dart';
import '../services/api_service.dart';
import '../services/session_controller.dart';
import '../utils/formatters.dart';
import '../widgets/async_state_views.dart';
import '../widgets/product_card.dart';
import 'order_summary_screen.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({
    super.key,
    required this.restaurant,
    required this.session,
  });

  final Restaurant restaurant;
  final SessionController session;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  final Map<int, int> _quantities = {};
  bool _isLoading = true;
  String? _errorMessage;
  List<Product> _products = const [];

  int get _itemCount => _quantities.values.fold(0, (sum, value) => sum + value);

  int get _subtotal {
    return _products.fold(
      0,
      (sum, product) => sum + product.price * (_quantities[product.id] ?? 0),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final products = await widget.session.apiService.getProducts(
        token: widget.session.token,
        restaurantId: widget.restaurant.id,
      );
      if (mounted) {
        setState(() {
          _products = products;
          _quantities.clear();
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } on Object {
      if (mounted) {
        setState(
          () => _errorMessage = 'No fue posible conectar con FoodPlease.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _addProduct(Product product) {
    setState(() {
      _quantities.update(product.id, (value) => value + 1, ifAbsent: () => 1);
    });
  }

  void _openSummary() {
    final selection = <Product, int>{};
    for (final product in _products) {
      final quantity = _quantities[product.id] ?? 0;
      if (quantity > 0) selection[product] = quantity;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderSummaryScreen(
          restaurant: widget.restaurant,
          selection: selection,
          session: widget.session,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    final sections = _products.map((product) => product.section).toSet();

    return Scaffold(
      appBar: AppBar(title: Text(restaurant.name)),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
            sliver: SliverList.list(
              children: [
                _RestaurantHeader(restaurant: restaurant),
                const SizedBox(height: 24),
                if (_isLoading)
                  const SizedBox(
                    height: 360,
                    child: LoadingView(message: 'Cargando menú...'),
                  )
                else if (_errorMessage != null)
                  SizedBox(
                    height: 360,
                    child: ApiErrorView(
                      message: _errorMessage!,
                      onRetry: _loadProducts,
                    ),
                  )
                else if (_products.isEmpty)
                  const SizedBox(
                    height: 320,
                    child: EmptyStateView(
                      icon: Icons.no_food_outlined,
                      title: 'Menú no disponible',
                      message: 'Este restaurante aún no tiene productos.',
                    ),
                  )
                else
                  for (final section in sections) ...[
                    Text(
                      section,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    for (final product in _products.where(
                      (product) => product.section == section,
                    )) ...[
                      ProductCard(
                        product: product,
                        quantity: _quantities[product.id] ?? 0,
                        onAdd: () => _addProduct(product),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFF1E7E1))),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subtotal',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      formatPrice(_subtotal),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const Key('view-order-button'),
                  onPressed: _itemCount == 0 ? null : _openSummary,
                  child: Text('Ver pedido ($_itemCount)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantHeader extends StatelessWidget {
  const _RestaurantHeader({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8A55), Color(0xFFF05236)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -18,
            child: Icon(
              Icons.lunch_dining_rounded,
              size: 146,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(
                Icons.lunch_dining_rounded,
                color: Colors.white,
                size: 44,
              ),
              const Spacer(),
              Text(
                restaurant.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _HeaderInfo(
                    icon: Icons.star_rounded,
                    text: restaurant.rating == 0
                        ? 'Sin rating'
                        : restaurant.rating.toStringAsFixed(1),
                  ),
                  _HeaderInfo(
                    icon: Icons.schedule_rounded,
                    text: restaurant.deliveryTime,
                  ),
                  _HeaderInfo(
                    icon: Icons.delivery_dining_rounded,
                    text: formatPrice(restaurant.deliveryFee),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderInfo extends StatelessWidget {
  const _HeaderInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: Colors.white),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
