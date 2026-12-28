import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';

class DonutSegment {
  const DonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class ReportDonutChart extends StatelessWidget {
  const ReportDonutChart({
    super.key,
    required this.segments,
    required this.total,
    required this.centerLabel,
    required this.centerValue,
  });

  final List<DonutSegment> segments;
  final double total;
  final String centerLabel;
  final String centerValue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, 240.0);
        final innerSize = size * 0.49;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) {
            return SizedBox(
              height: size,
              width: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(size),
                    painter: _DonutPainter(
                      segments: segments,
                      progress: progress,
                      total: total,
                      trackColor: context.palette.surfaceAlt,
                    ),
                  ),
                  Container(
                    width: innerSize,
                    height: innerSize,
                    decoration: BoxDecoration(
                      color: context.palette.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: context.palette.shadow,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          centerLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.palette.secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              centerValue,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: context.palette.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.segments,
    required this.progress,
    required this.total,
    required this.trackColor,
  });

  final List<DonutSegment> segments;
  final double progress;
  final double total;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius - 8);
    const strokeWidth = 28.0;

    final bgPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, bgPaint);

    if (total <= 0 || segments.isEmpty) {
      return;
    }

    final gap = segments.length > 1 ? 0.08 : 0.0;
    final totalGap = gap * segments.length;
    final available = (math.pi * 2 * progress) - totalGap;
    if (available <= 0) {
      return;
    }

    double start = -math.pi / 2;
    for (final segment in segments) {
      final sweep = available * (segment.value / total);
      if (sweep <= 0) {
        continue;
      }
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.total != total ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.segments != segments;
  }
}
