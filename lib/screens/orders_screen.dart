import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../services/session_controller.dart';
import '../utils/formatters.dart';
import '../widgets/async_state_views.dart';
import 'order_tracking_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.session, this.embedded = false});

  final SessionController session;
  final bool embedded;

  @override
  State<OrdersScreen> createState() => OrdersScreenState();
}

class OrdersScreenState extends State<OrdersScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<FoodOrder> _orders = const [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final orders = await widget.session.apiService.getMyOrders(
        token: widget.session.token,
      );
      if (mounted) setState(() => _orders = orders);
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

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();
    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pedidos')),
      body: content,
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const LoadingView(message: 'Cargando tus pedidos...');
    }
    if (_errorMessage != null) {
      return ApiErrorView(message: _errorMessage!, onRetry: loadOrders);
    }
    if (_orders.isEmpty) {
      return const EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'Aún no tienes pedidos',
        message: 'Tus pedidos aparecerán aquí después de confirmarlos.',
      );
    }

    final active = _orders.where((order) => !order.isDelivered).toList();
    final previous = _orders.where((order) => order.isDelivered).toList();
    return RefreshIndicator(
      onRefresh: loadOrders,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          Text(
            'Mis pedidos',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 28),
          const _SectionLabel('ACTIVOS'),
          const SizedBox(height: 11),
          if (active.isEmpty)
            const _InlineEmpty(message: 'No tienes pedidos activos.')
          else
            for (final order in active) ...[
              _OrderCard(
                order: order,
                active: true,
                onTracking: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => OrderTrackingScreen(order: order),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 20),
          const _SectionLabel('ANTERIORES'),
          const SizedBox(height: 11),
          if (previous.isEmpty)
            const _InlineEmpty(message: 'No tienes pedidos anteriores.')
          else
            for (final order in previous) ...[
              _OrderCard(order: order),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, this.active = false, this.onTracking});

  final FoodOrder order;
  final bool active;
  final VoidCallback? onTracking;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = active ? colorScheme.primary : const Color(0xFF2D9B6E);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: active
                        ? colorScheme.primaryContainer
                        : const Color(0xFFDFF3EA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    active
                        ? Icons.delivery_dining_rounded
                        : Icons.check_rounded,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.restaurantName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        'Pedido #${order.displayId}',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Text(
                  formatPrice(order.total),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      orderStatusLabel(order.status),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (onTracking != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onTracking,
                        child: const Text('Ver seguimiento'),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
