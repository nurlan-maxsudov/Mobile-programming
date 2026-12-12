import 'package:flutter/material.dart';

const _radius = BorderRadius.all(Radius.circular(24));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              key: Key('hero-box-$i'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(tag: 'box-$i', index: i, color: color, label: labels[i]),
              )),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: 'box-$i', // 1.
                      // T12: the same ClipRRect on both routes keeps the corners round in flight.
                      child: ClipRRect(borderRadius: _radius, child: Container(color: color)),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Hero(
                      tag: 'title-$i',
                      // Material gives the Text a style during the flight.
                      child: Material(
                        type: MaterialType.transparency,
                        child: Text(
                          labels[i],
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.index,
    required this.color,
    required this.label,
  });
  final String tag;
  final int index;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: tag, // 2.
              child: ClipRRect(
                borderRadius: _radius,
                child: Container(height: 300, color: color),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Hero(
              tag: 'title-$index',
              child: Material(
                type: MaterialType.transparency,
                child: Text(
                  label,
                  style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}
