import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../services/session_controller.dart';
import '../widgets/order_timeline.dart';

class CourierOrderScreen extends StatefulWidget {
  const CourierOrderScreen({
    super.key,
    required this.session,
    required this.initialOrder,
  });

  final SessionController session;
  final FoodOrder initialOrder;

  @override
  State<CourierOrderScreen> createState() => _CourierOrderScreenState();
}

class _CourierOrderScreenState extends State<CourierOrderScreen> {
  late FoodOrder _order;
  bool _isUpdating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
  }

  String? get _nextStatus => switch (_order.status) {
    'confirmed' || 'preparing' => 'ready',
    'ready' => 'on_the_way',
    'on_the_way' => 'delivered',
    _ => null,
  };

  String get _buttonLabel => switch (_order.status) {
    'confirmed' || 'preparing' => 'Marcar listo para despacho',
    'ready' => 'Iniciar entrega',
    'on_the_way' => 'Confirmar entrega',
    _ => 'Pedido entregado',
  };

  List<TimelineStep> get _steps {
    const statuses = ['confirmed', 'ready', 'on_the_way', 'delivered'];
    final normalizedStatus = _order.status == 'preparing'
        ? 'confirmed'
        : _order.status;
    final currentIndex = statuses.indexOf(normalizedStatus);
    final safeIndex = currentIndex < 0 ? 0 : currentIndex;
    return List.generate(statuses.length, (index) {
      final timelineStatus = _order.isDelivered || index < safeIndex
          ? TimelineStatus.completed
          : index == safeIndex
          ? TimelineStatus.active
          : TimelineStatus.pending;
      return TimelineStep(orderStatusLabel(statuses[index]), timelineStatus);
    });
  }

  Future<void> _updateStatus() async {
    final nextStatus = _nextStatus;
    if (nextStatus == null) return;
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });
    try {
      final updated = await widget.session.apiService.updateOrderStatus(
        token: widget.session.token,
        orderId: _order.id,
        status: nextStatus,
      );
      if (!mounted) return;
      setState(() => _order = updated);
      final message = nextStatus == 'delivered'
          ? 'Pedido entregado correctamente'
          : 'Estado actualizado correctamente';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } on Object {
      if (mounted) {
        setState(
          () => _errorMessage = 'No fue posible conectar con FoodPlease.',
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDelivered = _order.isDelivered;
    return Scaffold(
      appBar: AppBar(title: Text('Pedido #${_order.displayId}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDelivered
                    ? const Color(0xFFDFF3EA)
                    : colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(
                    isDelivered
                        ? Icons.check_circle_rounded
                        : Icons.delivery_dining_rounded,
                    color: isDelivered
                        ? const Color(0xFF247552)
                        : colorScheme.primary,
                    size: 34,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estado de entrega',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          orderStatusLabel(_order.status),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              Container(
                key: const Key('courier-update-error'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: colorScheme.error),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_errorMessage!)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Información de la ruta',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _AddressRow(
                      icon: Icons.storefront_rounded,
                      label: 'RETIRO',
                      title: _order.restaurantName,
                      address: _order.restaurantAddress.isEmpty
                          ? 'Dirección no informada'
                          : _order.restaurantAddress,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 17),
                      child: Divider(height: 1),
                    ),
                    _AddressRow(
                      icon: Icons.person_pin_circle_rounded,
                      label: 'CLIENTE',
                      title: _order.customerName,
                      address: _order.deliveryAddress.isEmpty
                          ? 'Dirección no informada'
                          : _order.deliveryAddress,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'Progreso de la entrega',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: OrderTimeline(steps: _steps),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          color: Colors.white,
          child: isDelivered
              ? Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDFF3EA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF247552),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Pedido entregado',
                        style: TextStyle(
                          color: Color(0xFF247552),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                )
              : FilledButton(
                  key: const Key('courier-action-button'),
                  onPressed: _isUpdating ? null : _updateStatus,
                  child: _isUpdating
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(_buttonLabel),
                ),
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.icon,
    required this.label,
    required this.title,
    required this.address,
  });

  final IconData icon;
  final String label;
  final String title;
  final String address;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: colorScheme.primary),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 3),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                address,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
