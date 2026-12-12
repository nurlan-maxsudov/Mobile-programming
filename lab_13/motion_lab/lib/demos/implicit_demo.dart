import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600), // 1.
                curve: Curves.easeInOut,
                width: _big ? 220 : 100, // 2.
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
              const SizedBox(height: 24),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),

              // T4: more implicit widgets driven by the same _big flag.
              AnimatedPadding(
                duration: const Duration(milliseconds: 500),
                padding: EdgeInsets.symmetric(vertical: _big ? 24 : 8),
                child: Container(height: 4, width: 160, color: Colors.teal.shade100),
              ),
              SizedBox(
                width: 240,
                height: 40,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack, // overshoots a little, then settles
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: const Icon(Icons.directions_run),
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 500),
                style: TextStyle(
                  fontSize: _big ? 28 : 16,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                  color: _big ? Colors.teal : Colors.grey,
                ),
                child: const Text('Big or small?'),
              ),
              const SizedBox(height: 24),

              // T5: a changing number in an AnimatedSwitcher.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Text(
                  '$_count',
                  key: ValueKey(_count),
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              FilledButton.tonal(
                onPressed: () => setState(() => _count++),
                child: const Text('Count +1'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big), // 3.
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
