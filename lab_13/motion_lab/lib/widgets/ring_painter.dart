import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T16: a grey full circle with a teal arc from the top.
/// [sweep] goes from 0 (empty) to 1 (full circle).
class RingPainter extends CustomPainter {
  RingPainter(this.sweep, {this.color = Colors.teal, this.strokeWidth = 12});
  final double sweep;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (math.min(size.width, size.height) - strokeWidth) / 2,
    );
    final track = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 2 * math.pi, false, track);
    // -pi/2 is twelve o'clock; the arc runs clockwise.
    canvas.drawArc(rect, -math.pi / 2, sweep * 2 * math.pi, false, arc);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.sweep != sweep || oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
