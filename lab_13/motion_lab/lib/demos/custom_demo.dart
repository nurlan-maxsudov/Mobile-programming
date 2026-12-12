import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo> with SingleTickerProviderStateMixin {
  // One repeating controller drives both the wave and the dots.
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(); // 4.

  double _ringTarget = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: Column(
          children: [
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // T16: the ring animates to its target with easeOutCubic.
                GestureDetector(
                  onTap: () => setState(() => _ringTarget = _ringTarget == 0.75 ? 0.25 : 0.75),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _ringTarget),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => CustomPaint(
                      painter: RingPainter(value),
                      child: SizedBox.square(
                        dimension: 140,
                        child: Center(
                          child: Text(
                            '${(value * 100).round()} %',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // T17: loading dots.
                // Stretch 4: own layer, so the dots repaint alone.
                RepaintBoundary(
                  child: CustomPaint(
                    painter: DotsPainter(_controller),
                    child: const SizedBox(width: 120, height: 40),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Tap the ring to change its target'),
            Expanded(
              // Stretch 4: the wave repaints every frame. Its own layer keeps
              // the ring, text and app bar from being repainted with it.
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: WavePainter(_controller, Colors.teal),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      );
}
