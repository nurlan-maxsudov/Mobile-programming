import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T17: three loading dots that grow and shrink one after another,
/// all driven by one repeating animation.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, {this.color = Colors.teal}) : super(repaint: progress);
  final Animation<double> progress;
  final Color color;

  static const _count = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final gap = size.width / _count;
    final maxRadius = math.min(gap, size.height) / 2 * 0.8;
    for (var i = 0; i < _count; i++) {
      // Dot i is a third of a cycle behind dot i - 1.
      final wave = math.sin((progress.value + i / _count) * 2 * math.pi); // -1..1
      final radius = maxRadius * (0.55 + 0.45 * wave); // 10 % .. 100 %
      canvas.drawCircle(Offset(gap * (i + 0.5), size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
