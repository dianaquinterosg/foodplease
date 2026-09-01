import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../services/session_controller.dart';
import '../utils/formatters.dart';
import '../widgets/async_state_views.dart';
import 'courier_order_screen.dart';
import 'login_screen.dart';

class CourierHomeScreen extends StatefulWidget {
  const CourierHomeScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<CourierHomeScreen> createState() => _CourierHomeScreenState();
}

class _CourierHomeScreenState extends State<CourierHomeScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<FoodOrder> _orders = const [];

  int get _estimatedEarnings =>
      _orders.fold(0, (sum, order) => sum + order.courierFee);

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final orders = await widget.session.apiService.getCourierOrders(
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

  void _logout() {
    widget.session.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(session: widget.session),
      ),
      (_) => false,
    );
  }

  Future<void> _openOrder(FoodOrder order) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CourierOrderScreen(session: widget.session, initialOrder: order),
      ),
    );
    if (mounted) await _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            key: const Key('courier-logout-button'),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          children: [
            Text(
              'Hola, ${widget.session.currentUser?.name.isNotEmpty == true ? widget.session.currentUser!.name : 'Repartidor'} 🛵',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 5),
            Text(
              'Pedidos disponibles',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3F6D5B), Color(0xFF244C3E)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.inventory_2_rounded,
                      value: '${_orders.length}',
                      label: _orders.length == 1
                          ? 'pedido disponible'
                          : 'pedidos disponibles',
                    ),
                  ),
                  const SizedBox(
                    height: 52,
                    child: VerticalDivider(color: Color(0x66FFFFFF)),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.payments_rounded,
                      value: _estimatedEarnings == 0
                          ? 'Por confirmar'
                          : formatPrice(_estimatedEarnings),
                      label: 'ganancia estimada',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Cerca de ti',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 13),
            if (_isLoading)
              const SizedBox(
                height: 340,
                child: LoadingView(message: 'Buscando pedidos...'),
              )
            else if (_errorMessage != null)
              SizedBox(
                height: 340,
                child: ApiErrorView(
                  message: _errorMessage!,
                  onRetry: _loadOrders,
                ),
              )
            else if (_orders.isEmpty)
              const SizedBox(
                height: 300,
                child: EmptyStateView(
                  icon: Icons.delivery_dining_outlined,
                  title: 'No hay pedidos disponibles',
                  message: 'Desliza hacia abajo para volver a consultar.',
                ),
              )
            else
              for (final order in _orders) ...[
                _CourierOrderCard(
                  order: order,
                  onOpen: () => _openOrder(order),
                ),
                const SizedBox(height: 14),
              ],
          ],
        ),
      ),
    );
  }
}

class _CourierOrderCard extends StatelessWidget {
  const _CourierOrderCard({required this.order, required this.onOpen});

  final FoodOrder order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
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
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.lunch_dining_rounded,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #${order.displayId}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.restaurantName,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (order.courierFee > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFF3EA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      formatPrice(order.courierFee),
                      style: const TextStyle(
                        color: Color(0xFF247552),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _DistanceMetric(
                    icon: Icons.storefront_rounded,
                    label: 'Retiro',
                    value: order.pickupDistance.isEmpty
                        ? 'Por confirmar'
                        : order.pickupDistance,
                  ),
                ),
                Expanded(
                  child: _DistanceMetric(
                    icon: Icons.home_rounded,
                    label: 'Entrega',
                    value: order.deliveryDistance.isEmpty
                        ? 'Por confirmar'
                        : order.deliveryDistance,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(onPressed: onOpen, child: const Text('Ver pedido')),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 25),
        const SizedBox(height: 8),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 11),
        ),
      ],
    );
  }
}

class _DistanceMetric extends StatelessWidget {
  const _DistanceMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
