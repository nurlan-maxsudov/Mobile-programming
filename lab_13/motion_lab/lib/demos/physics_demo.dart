import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

// T10: two controllers now, so TickerProviderStateMixin instead of the Single one.
class _PhysicsDemoState extends State<PhysicsDemo> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(vsync: this); // 9.
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(Alignment.center);

  // Stretch 1: a fast fling slides the card off screen with friction.
  // After one second of friction only 5 % of the speed is left.
  static const _friction = 0.05;
  bool _flinging = false;
  bool _dismissed = false;

  // T10: a second, bounded controller for the falling ball.
  // 0 = top, 1 = floor. Values past 1 (up to 2) mean "pushed into the floor"
  // by the spring; _ballY mirrors them back up, which reads as a bounce.
  late final AnimationController _drop =
      AnimationController(vsync: this, lowerBound: 0, upperBound: 2);
  bool _bouncing = false;

  static const _gravity = 2.0; // units per second², falling 1 unit
  // Speed at the floor: v = √(2·a·d) = √(2 · 2 · 1) = 2 units/s.
  static final _impactSpeed = math.sqrt(2 * _gravity * 1);

  /// 0 = top, 1 = floor; the part of the spring below the floor is mirrored up.
  double get _ballY => 1 - (_drop.value - 1).abs();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _flinging) {
        setState(() {
          _flinging = false;
          _dismissed = true; // the card has slid off screen and stopped
        });
      }
    });
    _drop.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      if (_bouncing) {
        _bouncing = false; // the bounce has settled: stop here
        return;
      }
      // The ball hit the floor: a short spring makes it bounce. The spring
      // starts at the floor with the speed the ball hit it with, so there is
      // no jump in speed. Low damping: each bounce is about half the last one.
      _bouncing = true;
      const spring = SpringDescription(mass: 1, stiffness: 45, damping: 2.5);
      _drop.animateWith(SpringSimulation(spring, 1, 1, _impactSpeed));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  /// Stretch 1: a fling that would carry the card off screen uses friction;
  /// a slow release springs back to the centre.
  void _release(Offset pixelsPerSecond, Size size) {
    // Velocity in Alignment units per second (the screen is 2 units wide and tall).
    final velocity = Alignment(
      pixelsPerSecond.dx / (size.width / 2),
      pixelsPerSecond.dy / (size.height / 2),
    );
    // A FrictionSimulation with start speed v travels v / -ln(drag) in total.
    final travel = -1 / math.log(_friction);
    final end = _dragAlignment + velocity * travel;
    if (end.x.abs() > 3 || end.y.abs() > 3) {
      _fling(velocity);
    } else {
      _runSpring(pixelsPerSecond, size);
    }
  }

  void _fling(Alignment velocity) {
    _flinging = true;
    // The controller value is "distance in units of one second of start speed":
    // value 1 means the card moved by exactly `velocity`.
    _animation = _controller.drive(
      AlignmentTween(begin: _dragAlignment, end: _dragAlignment + velocity),
    );
    _controller.animateWith(FrictionSimulation(_friction, 0, 1));
  }

  void _bringBack(Size size) {
    setState(() => _dismissed = false);
    _runSpring(Offset.zero, size); // spring from off screen back to the centre
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _flinging = false;
    _animation = _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(pixelsPerSecond.dx / size.width, pixelsPerSecond.dy / size.height).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12); // 10.
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity)); // 11.
  }

  void _dropBall() {
    _bouncing = false;
    _drop.value = 0;
    _drop.animateWith(GravitySimulation(_gravity, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          const Positioned(
            left: 16,
            top: 16,
            child: Text('Drag and release: slow springs back, a fast fling flies off'),
          ),
          GestureDetector(
            onPanDown: (_) {
              _flinging = false;
              _controller.stop();
            },
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) => _release(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(child: Padding(padding: EdgeInsets.all(24), child: FlutterLogo(size: 96))),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _drop,
              builder: (context, child) => Align(
                alignment: Alignment(0.7, -1 + 2 * _ballY),
                child: child,
              ),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.deepOrange, shape: BoxShape.circle),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_dismissed) ...[
            FloatingActionButton.extended(
              heroTag: 'bring-back', // two FABs on one route need different hero tags
              onPressed: () => _bringBack(size),
              icon: const Icon(Icons.undo),
              label: const Text('Bring back'),
            ),
            const SizedBox(width: 12),
          ],
          FloatingActionButton.extended(
            heroTag: 'drop',
            onPressed: _dropBall,
            icon: const Icon(Icons.arrow_downward),
            label: const Text('Drop'),
          ),
        ],
      ),
    );
  }
}
