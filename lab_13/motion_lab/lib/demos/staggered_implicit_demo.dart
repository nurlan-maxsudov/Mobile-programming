import 'package:flutter/material.dart';

/// Stretch 3: the staggered demo rebuilt with implicit widgets only.
///
/// There is no AnimationController. Each stage is an implicit widget whose
/// target depends on [_step]; its onEnd callback moves [_step] on, which
/// starts the next stage. Stage k is "on" when _step >= k:
///   1 opacity, 2 width, 3 border radius, 4 colour.
class StaggeredImplicitDemo extends StatefulWidget {
  const StaggeredImplicitDemo({super.key});

  @override
  State<StaggeredImplicitDemo> createState() => _StaggeredImplicitDemoState();
}

class _StaggeredImplicitDemoState extends State<StaggeredImplicitDemo> {
  static const _stages = 4;

  int _step = 0;
  bool _forward = false;

  /// Called when stage [stage] has finished animating.
  void _onEnd(int stage) {
    if (_forward && _step == stage && stage < _stages) {
      setState(() => _step = stage + 1); // start the next stage
    } else if (!_forward && _step == stage - 1 && stage > 1) {
      setState(() => _step = stage - 2); // undo the stage before it
    }
  }

  /// Plays forward from the start, or backward from the end. A tap during a
  /// run turns it around: the running stage goes back the way it came.
  void _toggle() => setState(() {
        _forward = !_forward;
        _step += _forward ? 1 : -1;
      });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_step >= 3 ? 75 : 4);
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered (implicit only)')),
      body: Center(
        child: AnimatedOpacity(
          // Stage 1
          opacity: _step >= 1 ? 1 : 0,
          duration: const Duration(milliseconds: 500),
          onEnd: () => _onEnd(1),
          child: AnimatedContainer(
            // Stage 2
            key: const Key('stagger-implicit-box'),
            width: _step >= 2 ? 200 : 50,
            height: 150,
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOut,
            onEnd: () => _onEnd(2),
            child: TweenAnimationBuilder<BorderRadius?>(
              // Stage 3
              tween: BorderRadiusTween(begin: BorderRadius.circular(4), end: radius),
              duration: const Duration(milliseconds: 600),
              onEnd: () => _onEnd(3),
              builder: (context, radius, child) => ClipRRect(
                borderRadius: radius ?? BorderRadius.zero,
                child: child,
              ),
              child: TweenAnimationBuilder<Color?>(
                // Stage 4
                tween: ColorTween(
                  begin: Colors.indigo,
                  end: _step >= 4 ? Colors.orange : Colors.indigo,
                ),
                duration: const Duration(milliseconds: 500),
                onEnd: () => _onEnd(4),
                builder: (context, color, _) => ColoredBox(color: color ?? Colors.indigo),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggle,
        child: Icon(_forward ? Icons.replay : Icons.play_arrow),
      ),
    );
  }
}
