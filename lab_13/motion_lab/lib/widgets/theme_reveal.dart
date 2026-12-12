import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Stretch 2: switches between light and dark theme with a circle that grows
/// from the tapped point.
///
/// How it works: before the switch, the whole app is captured as an image
/// (RepaintBoundary.toImage). The theme then changes underneath, and the old
/// image is laid on top with a hole cut out of it by a ClipPath. An explicit
/// controller grows the hole from 0 to the farthest corner, which reveals the
/// new theme.
class ThemeReveal extends StatefulWidget {
  const ThemeReveal({super.key, required this.builder});

  /// Builds the app (a MaterialApp) for the current theme mode.
  final Widget Function(BuildContext context, ThemeMode mode) builder;

  /// The nearest ThemeReveal above [context], or null if there is none
  /// (for example in a widget test that pumps a single screen).
  static ThemeRevealState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<ThemeRevealState>();

  @override
  State<ThemeReveal> createState() => ThemeRevealState();
}

class ThemeRevealState extends State<ThemeReveal> with SingleTickerProviderStateMixin {
  final _boundaryKey = GlobalKey();
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _progress =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

  ThemeMode _mode = ThemeMode.light;
  ui.Image? _snapshot; // the old theme, shown on top while the circle grows
  Offset _center = Offset.zero;

  bool get isDark => _mode == ThemeMode.dark;

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  /// Switches the theme with a circle growing from [center] (global position).
  Future<void> toggle(Offset center) async {
    if (_controller.isAnimating) return;
    final boundary = _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: View.of(context).devicePixelRatio);
    if (!mounted) {
      image.dispose();
      return;
    }
    setState(() {
      _snapshot?.dispose();
      _snapshot = image;
      _center = center;
      _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    });
    try {
      await _controller.forward(from: 0).orCancel;
    } on TickerCanceled {
      return; // disposed while running: dispose() frees the image
    }
    if (!mounted) return;
    setState(() {
      _snapshot?.dispose();
      _snapshot = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.builder(context, _mode)),
        if (snapshot != null)
          AbsorbPointer(
            // No taps while the old screen still covers part of the new one.
            child: AnimatedBuilder(
              animation: _progress,
              builder: (context, child) => ClipPath(
                clipper: _HoleClipper(_center, _progress.value),
                child: child,
              ),
              child: RawImage(image: snapshot, fit: BoxFit.fill),
            ),
          ),
      ],
    );
  }
}

/// The full rectangle minus a circle: evenOdd fill makes the circle a hole.
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper(this.center, this.fraction);

  final Offset center;
  final double fraction; // 0 = no hole, 1 = the hole covers the whole screen

  @override
  Path getClip(Size size) {
    // The circle must reach the corner farthest from the tap.
    final maxRadius = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - center).distance).reduce(math.max);
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: maxRadius * fraction));
  }

  @override
  bool shouldReclip(_HoleClipper oldClipper) =>
      oldClipper.center != center || oldClipper.fraction != fraction;
}
