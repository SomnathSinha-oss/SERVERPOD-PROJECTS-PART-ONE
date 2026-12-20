import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/habit_theme.dart';

/// Today's completion progress ring card displayed in the Left Sidebar.
class CompletionRingCard extends StatelessWidget {
  const CompletionRingCard({
    super.key,
    required this.completed,
    required this.total,
    required this.bestStreak,
  });

  final int completed;
  final int total;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: HabitTheme.cardDecoration(
        color: HabitPalette.background,
        borderColor: HabitPalette.border,
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 58,
            height: 58,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CustomPaint(
                  painter: _RingPainter(
                    progress: value,
                    trackColor: HabitPalette.heatmapLevel0,
                    activeColor: value >= 1.0
                        ? HabitPalette.emerald
                        : HabitPalette.emeraldMuted,
                  ),
                  child: Center(
                    child: Text(
                      '$percent%',
                      style: HabitMetricsText.label(
                        color: HabitPalette.textPrimary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'TODAY',
                  style: HabitMetricsText.caption(
                    color: HabitPalette.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$completed / $total completed',
                  style: HabitMetricsText.value(
                    color: HabitPalette.textPrimary,
                  ).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: HabitPalette.emerald,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Best active: ${bestStreak}d',
                        overflow: TextOverflow.ellipsis,
                        style: HabitMetricsText.caption(
                          color: HabitPalette.emerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 5.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final arcPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
