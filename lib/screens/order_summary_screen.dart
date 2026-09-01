import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/restaurant.dart';
import '../services/api_service.dart';
import '../services/session_controller.dart';
import '../utils/formatters.dart';
import 'order_tracking_screen.dart';

class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({
    super.key,
    required this.restaurant,
    required this.selection,
    required this.session,
  });

  final Restaurant restaurant;
  final Map<Product, int> selection;
  final SessionController session;

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  bool _isSubmitting = false;
  String? _errorMessage;

  int get subtotal => widget.selection.entries.fold(
    0,
    (sum, entry) => sum + entry.key.price * entry.value,
  );

  Future<void> _confirmOrder() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final order = await widget.session.apiService.createOrder(
        token: widget.session.token,
        restaurantId: widget.restaurant.id,
        deliveryAddress: 'Av. Principal 1234',
        items: {
          for (final entry in widget.selection.entries)
            entry.key.id: entry.value,
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido creado correctamente')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderTrackingScreen(order: order),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } on Object {
      if (mounted) {
        setState(
          () => _errorMessage = 'No fue posible conectar con FoodPlease.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = subtotal + widget.restaurant.deliveryFee;
    return Scaffold(
      appBar: AppBar(title: const Text('Tu pedido')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.lunch_dining_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Text(
                            widget.restaurant.name,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1),
                    ),
                    for (final entry in widget.selection.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                '${entry.value}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(child: Text(entry.key.name)),
                            Text(
                              formatPrice(entry.key.price * entry.value),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 24),
                    _PriceRow(label: 'Subtotal', amount: subtotal),
                    const SizedBox(height: 9),
                    _PriceRow(
                      label: 'Costo de despacho',
                      amount: widget.restaurant.deliveryFee,
                    ),
                    const Divider(height: 26),
                    _PriceRow(
                      label: 'TOTAL ESTIMADO',
                      amount: total,
                      emphasized: true,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'El total definitivo será calculado por FoodPlease.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                key: const Key('create-order-error'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_errorMessage!)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Dirección de entrega',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.location_on_rounded,
              title: 'Av. Principal 1234',
              subtitle: 'Dirección de demostración',
            ),
            const SizedBox(height: 22),
            Text(
              'Forma de pago',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.credit_card_rounded,
              title: 'Pago con tarjeta',
              subtitle: 'Solo demostración •••• 4242',
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          color: Colors.white,
          child: FilledButton(
            key: const Key('confirm-order-button'),
            onPressed: _isSubmitting ? null : _confirmOrder,
            child: _isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text('Confirmar pedido · ${formatPrice(total)}'),
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.amount,
    this.emphasized = false,
  });

  final String label;
  final int amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: emphasized ? 18 : 14,
      fontWeight: emphasized ? FontWeight.w900 : FontWeight.w600,
      color: emphasized ? Theme.of(context).colorScheme.primary : null,
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: 12),
        Text(formatPrice(amount), style: style),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.check_circle_rounded, color: Color(0xFF2D9B6E)),
          ],
        ),
      ),
    );
  }
}
