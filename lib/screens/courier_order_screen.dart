import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/order_timeline.dart';

enum _DeliveryState { pickedUp, onWay, delivered }

class CourierOrderScreen extends StatefulWidget {
  const CourierOrderScreen({super.key});

  @override
  State<CourierOrderScreen> createState() => _CourierOrderScreenState();
}

class _CourierOrderScreenState extends State<CourierOrderScreen> {
  _DeliveryState _state = _DeliveryState.pickedUp;

  String get _statusText => switch (_state) {
    _DeliveryState.pickedUp => 'Pedido retirado',
    _DeliveryState.onWay => 'En camino',
    _DeliveryState.delivered => 'Entregado',
  };

  List<TimelineStep> get _steps {
    if (_state == _DeliveryState.pickedUp) {
      return const [
        TimelineStep('Pedido aceptado', TimelineStatus.completed),
        TimelineStep('Llegada al local', TimelineStatus.completed),
        TimelineStep('Pedido retirado', TimelineStatus.active),
        TimelineStep('En camino', TimelineStatus.pending),
        TimelineStep('Entregado', TimelineStatus.pending),
      ];
    }
    if (_state == _DeliveryState.onWay) {
      return const [
        TimelineStep('Pedido aceptado', TimelineStatus.completed),
        TimelineStep('Llegada al local', TimelineStatus.completed),
        TimelineStep('Pedido retirado', TimelineStatus.completed),
        TimelineStep('En camino', TimelineStatus.active),
        TimelineStep('Entregado', TimelineStatus.pending),
      ];
    }
    return const [
      TimelineStep('Pedido aceptado', TimelineStatus.completed),
      TimelineStep('Llegada al local', TimelineStatus.completed),
      TimelineStep('Pedido retirado', TimelineStatus.completed),
      TimelineStep('En camino', TimelineStatus.completed),
      TimelineStep('Entregado', TimelineStatus.completed),
    ];
  }

  void _advanceState() {
    if (_state == _DeliveryState.pickedUp) {
      setState(() => _state = _DeliveryState.onWay);
      return;
    }
    if (_state == _DeliveryState.onWay) {
      setState(() => _state = _DeliveryState.delivered);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido entregado correctamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDelivered = _state == _DeliveryState.delivered;
    return Scaffold(
      appBar: AppBar(title: const Text('Pedido #FP1024')),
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
                          _statusText,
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
                      title: activeOrder.restaurantName,
                      address: activeOrder.restaurantAddress,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 17),
                      child: Divider(height: 1),
                    ),
                    _AddressRow(
                      icon: Icons.person_pin_circle_rounded,
                      label: 'CLIENTE',
                      title: 'Cliente Demo',
                      address: activeOrder.customerAddress,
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
                        'Entrega completada',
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
                  onPressed: _advanceState,
                  child: Text(
                    _state == _DeliveryState.pickedUp
                        ? 'Iniciar entrega'
                        : 'Confirmar entrega',
                  ),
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
