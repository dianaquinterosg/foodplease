import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/product.dart';
import '../models/restaurant.dart';
import '../widgets/product_card.dart';
import 'order_summary_screen.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  final Map<String, int> _quantities = {};

  int get _itemCount => _quantities.values.fold(0, (sum, value) => sum + value);

  int get _subtotal {
    return widget.restaurant.products.fold(
      0,
      (sum, product) => sum + product.price * (_quantities[product.id] ?? 0),
    );
  }

  void _addProduct(Product product) {
    setState(() {
      _quantities.update(product.id, (value) => value + 1, ifAbsent: () => 1);
    });
  }

  void _openSummary() {
    final selection = <Product, int>{};
    for (final product in widget.restaurant.products) {
      final quantity = _quantities[product.id] ?? 0;
      if (quantity > 0) {
        selection[product] = quantity;
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderSummaryScreen(
          restaurant: widget.restaurant,
          selection: selection,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    final sections = restaurant.products
        .map((product) => product.section)
        .toSet();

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
                for (final section in sections) ...[
                  Text(
                    section,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  for (final product in restaurant.products.where(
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
                    text: '${restaurant.rating}',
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
