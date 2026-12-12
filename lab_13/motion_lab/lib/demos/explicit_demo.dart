import 'package:flutter/material.dart';

class ExplicitDemo extends StatefulWidget {
  const ExplicitDemo({super.key});

  @override
  State<ExplicitDemo> createState() => _ExplicitDemoState();
}

class _ExplicitDemoState extends State<ExplicitDemo>
    with SingleTickerProviderStateMixin { // 1.
  late final AnimationController _controller = AnimationController(
    vsync: this, // 2.
    duration: const Duration(seconds: 2),
  );
  late final Animation<double> _turns =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut); // 3.

  AnimationStatus _status = AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    // T8: show the latest status.
    _controller.addStatusListener((status) => setState(() => _status = status));
  }

  @override
  void dispose() {
    _controller.dispose(); // 4.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explicit animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(turns: _turns, child: const FlutterLogo(size: 120)), // 5.
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Text('${(_controller.value * 100).round()} %'),
            ),
            Text('Status: ${_status.name}'),
            // T8: dragging the slider scrubs the animation.
            SizedBox(
              width: 300,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Slider(
                  value: _controller.value,
                  onChanged: (v) {
                    _controller.stop();
                    _controller.value = v;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: OverflowBar(
            alignment: MainAxisAlignment.center,
            spacing: 8,
            overflowSpacing: 8,
            overflowAlignment: OverflowBarAlignment.center,
            children: [
              FilledButton(onPressed: () => _controller.forward(), child: const Text('Forward')),
              FilledButton(onPressed: () => _controller.reverse(), child: const Text('Reverse')),
              FilledButton(onPressed: () => _controller.repeat(), child: const Text('Repeat')),
              FilledButton(
                onPressed: () => _controller.repeat(reverse: true),
                child: const Text('Ping-pong'),
              ),
              OutlinedButton(onPressed: () => _controller.stop(), child: const Text('Stop')),
            ],
          ),
        ),
      ),
    );
  }
}
