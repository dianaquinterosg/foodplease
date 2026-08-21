import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../widgets/order_timeline.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const steps = [
      TimelineStep('Pedido confirmado', TimelineStatus.completed),
      TimelineStep('En preparación', TimelineStatus.completed),
      TimelineStep('Listo para despacho', TimelineStatus.completed),
      TimelineStep('En camino', TimelineStatus.active),
      TimelineStep('Entregado', TimelineStatus.pending),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pedido #FP1024')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8754), Color(0xFFF05236)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.delivery_dining_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                  const SizedBox(height: 17),
                  Text(
                    'Tu pedido está en camino',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${activeOrder.courierName} está llevando tu pedido',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _SimulatedMap(),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.schedule_rounded,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Entrega estimada',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activeOrder.estimatedDelivery,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'Estado del pedido',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 18),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: OrderTimeline(steps: steps),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimulatedMap extends StatelessWidget {
  const _SimulatedMap();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0E5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDDE5D7)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _MapPainter())),
          const Positioned(
            left: 22,
            bottom: 33,
            child: _MapPin(
              icon: Icons.restaurant_rounded,
              label: 'Restaurante',
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 75,
            child: Center(
              child: _MapPin(
                icon: Icons.delivery_dining_rounded,
                label: 'Carlos',
                emphasized: true,
              ),
            ),
          ),
          const Positioned(
            right: 22,
            top: 25,
            child: _MapPin(icon: Icons.home_rounded, label: 'Tu hogar'),
          ),
          Positioned(
            left: 14,
            top: 13,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Seguimiento simulado',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.icon,
    required this.label,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final color = emphasized
        ? Theme.of(context).colorScheme.primary
        : const Color(0xFF315B49);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: emphasized ? 48 : 42,
          height: emphasized ? 48 : 42,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: emphasized ? 27 : 23),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final roadEdgePaint = Paint()
      ..color = const Color(0xFFD5DED0)
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    final routePaint = Paint()
      ..color = const Color(0xFFF0642F)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final roads = [
      (
        Offset(-10, size.height * 0.25),
        Offset(size.width + 10, size.height * 0.76),
      ),
      (
        Offset(size.width * 0.18, size.height + 10),
        Offset(size.width * 0.42, -10),
      ),
      (
        Offset(size.width * 0.72, size.height + 10),
        Offset(size.width * 0.92, -10),
      ),
    ];
    for (final road in roads) {
      canvas.drawLine(road.$1, road.$2, roadEdgePaint);
      canvas.drawLine(road.$1, road.$2, roadPaint);
    }

    final path = Path()
      ..moveTo(size.width * 0.17, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.6,
        size.width * 0.5,
        size.height * 0.46,
      )
      ..quadraticBezierTo(
        size.width * 0.67,
        size.height * 0.32,
        size.width * 0.82,
        size.height * 0.25,
      );
    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
