import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One colored arc of a [DonutChart], sized proportionally to [value].
class DonutSlice {
  const DonutSlice({required this.value, required this.color});

  final double value;
  final Color color;
}

/// A ring chart built from [DonutSlice]s, with an optional widget centered
/// in the hole (mirrors the design's `conic-gradient` ring).
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.slices,
    required this.size,
    this.strokeWidth = 22,
    this.centerChild,
  });

  final List<DonutSlice> slices;
  final double size;
  final double strokeWidth;
  final Widget? centerChild;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(slices: slices, strokeWidth: strokeWidth),
          ),
          if (centerChild != null)
            Padding(
              padding: EdgeInsets.all(strokeWidth * 1.6),
              child: centerChild,
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.slices, required this.strokeWidth});

  final List<DonutSlice> slices;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    var startAngle = -math.pi / 2;

    for (final slice in slices) {
      if (slice.value <= 0) continue;
      final sweep = (slice.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.strokeWidth != strokeWidth;
}
