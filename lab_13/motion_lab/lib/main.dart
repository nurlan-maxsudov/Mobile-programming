import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'demos/animated_list_demo.dart';
import 'demos/custom_demo.dart';
import 'demos/designer_demo.dart';
import 'demos/explicit_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/physics_demo.dart';
import 'demos/precanned_demo.dart';
import 'demos/shopping_list_demo.dart';
import 'demos/staggered_demo.dart';
import 'demos/staggered_implicit_demo.dart';
import 'demos/staggered_list_demo.dart';
import 'demos/tween_demo.dart';
import 'widgets/theme_reveal.dart';

void main() {
  timeDilation = 1.0; // try 5.0: everything runs 5x slower
  runApp(const MotionLabApp());
}

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) => ThemeReveal(
        // Stretch 2: the circle reveal does the theme animation, so the
        // MaterialApp's own cross-fade is turned off.
        builder: (context, mode) => MaterialApp(
          title: 'Motion Lab',
          theme: ThemeData(colorSchemeSeed: Colors.teal),
          darkTheme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark),
          themeMode: mode,
          themeAnimationDuration: Duration.zero,
          home: const HomeScreen(),
        ),
      );
}

class Demo {
  const Demo(this.title, this.builder);
  final String title;
  final WidgetBuilder builder;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final demos = <Demo>[
    Demo('1 · Tween', (_) => const TweenDemo()),
    Demo('2 · Physics', (_) => const PhysicsDemo()),
    Demo('3 · Pre-canned', (_) => const PrecannedDemo()),
    Demo('4 · Implicit', (_) => const ImplicitDemo()),
    Demo('5 · Explicit', (_) => const ExplicitDemo()),
    Demo('6 · Custom', (_) => const CustomDemo()),
    Demo('7 · Lottie / Rive', (_) => const DesignerDemo()),
    Demo('8 · Shared element', (_) => const HeroDemo()),
    Demo('9 · Staggered', (_) => const StaggeredDemo()),
    Demo('9 · Staggered (implicit only)', (_) => const StaggeredImplicitDemo()),
    Demo('9 · Staggered list entrance', (_) => const StaggeredListDemo()),
    Demo('10 · Animated list', (_) => const AnimatedListDemo()),
    Demo('10 · Shopping list', (_) => const ShoppingListDemo()),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Motion Lab'),
          actions: const [ThemeToggleButton()],
        ),
        body: ListView(
          children: [
            for (final d in demos)
              ListTile(
                title: Text(d.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: d.builder)),
              ),
          ],
        ),
      );
}

/// Stretch 2: switches light/dark with a circle growing from the tapped point.
class ThemeToggleButton extends StatefulWidget {
  const ThemeToggleButton({super.key});

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton> {
  Offset _tap = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final reveal = ThemeReveal.maybeOf(context);
    if (reveal == null) return const SizedBox.shrink();
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Listener sees the pointer-down position without joining the gesture
    // arena, so the IconButton still gets its tap.
    return Listener(
      onPointerDown: (event) => _tap = event.position,
      child: IconButton(
        tooltip: dark ? 'Light theme' : 'Dark theme',
        icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
        onPressed: () => reveal.toggle(_tap),
      ),
    );
  }
}
