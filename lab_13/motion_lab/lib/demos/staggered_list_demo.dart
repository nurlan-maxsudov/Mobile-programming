import 'package:flutter/material.dart';

/// T9: five tiles slide in from the left one after another, driven by one controller.
class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  static const _count = 5;

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  late final List<Animation<Offset>> _slides = [
    for (var i = 0; i < _count; i++)
      Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
        ),
      ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered list entrance')),
      body: ListView(
        children: [
          for (var i = 0; i < _count; i++)
            SlideTransition(
              position: _slides[i],
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text('Tile ${i + 1}'),
                  subtitle: Text('Interval(${(i * 0.1).toStringAsFixed(1)}, '
                      '${(i * 0.1 + 0.5).toStringAsFixed(1)})'),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.forward(from: 0),
        child: const Icon(Icons.replay),
      ),
    );
  }
}
