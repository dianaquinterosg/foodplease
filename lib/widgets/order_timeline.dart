import 'package:flutter/material.dart';

enum TimelineStatus { completed, active, pending }

class TimelineStep {
  const TimelineStep(this.label, this.status);

  final String label;
  final TimelineStatus status;
}

class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        final color = switch (step.status) {
          TimelineStatus.completed => const Color(0xFF2D9B6E),
          TimelineStatus.active => colorScheme.primary,
          TimelineStatus.pending => const Color(0xFFD8CDC7),
        };
        final icon = switch (step.status) {
          TimelineStatus.completed => Icons.check_rounded,
          TimelineStatus.active => Icons.circle,
          TimelineStatus.pending => Icons.circle_outlined,
        };

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 34,
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: step.status == TimelineStatus.pending
                            ? Colors.white
                            : color,
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2),
                      ),
                      child: Icon(
                        icon,
                        size: step.status == TimelineStatus.active ? 9 : 17,
                        color: step.status == TimelineStatus.pending
                            ? color
                            : Colors.white,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: step.status == TimelineStatus.completed
                              ? const Color(0xFF2D9B6E)
                              : const Color(0xFFE6DDD8),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 24, top: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: step.status == TimelineStatus.active
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: step.status == TimelineStatus.pending
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                      ),
                      if (step.status == TimelineStatus.active) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Estado actual',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
