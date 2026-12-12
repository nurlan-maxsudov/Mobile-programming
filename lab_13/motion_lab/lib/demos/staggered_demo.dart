import 'package:flutter/material.dart';

class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  late final Animation<double> _opacity = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.25)), // 6.
  );
  late final Animation<double> _width = Tween<double>(begin: 50, end: 200).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.25, 0.6, curve: Curves.easeOut)),
  );
  late final Animation<BorderRadius?> _radius = BorderRadiusTween(
    begin: BorderRadius.circular(4),
    end: BorderRadius.circular(75),
  ).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.8))); // 7.
  late final Animation<Color?> _color = ColorTween(begin: Colors.indigo, end: Colors.orange)
      .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.75, 1.0)));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered animation')),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller, // 8.
          builder: (context, child) => Opacity(
            opacity: _opacity.value,
            child: Container(
              key: const Key('stagger-box'),
              width: _width.value,
              height: 150,
              decoration: BoxDecoration(color: _color.value, borderRadius: _radius.value),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.isCompleted ? _controller.reverse() : _controller.forward(),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
