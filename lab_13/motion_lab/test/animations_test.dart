import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/staggered_implicit_demo.dart';
import 'package:motion_lab/main.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  group('Part 2 · implicit and tween', () {
    testWidgets('AnimatedContainer grows from 100 to 220', (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // start the animation
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity fades the text in to 1.0', (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, closeTo(0.2, 1e-9));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('Part 3 · explicit and staggered', () {
    testWidgets('Forward for one second shows 50 %', (tester) async {
      await tester.pumpWidget(_app(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('Staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(_app(const StaggeredDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('stagger-box'))).width, 200);
    });
  });

  group('Part 4 · Hero and list', () {
    testWidgets('AnimatedList adds Item 4 and removes it again', (tester) async {
      await tester.pumpWidget(_app(const AnimatedListDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // start the insert animation (value 0, row has no height yet)
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      final delete = find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      );
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('Tapping the first Hero box opens box-0', (tester) async {
      await tester.pumpWidget(_app(const HeroDemo()));
      await tester.tap(find.byKey(const Key('hero-box-0')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('box-0')),
        findsOneWidget,
      );
    });
  });

  group('Part 5 · custom', () {
    test('RingPainter repaints only when the sweep changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo paints a wave for one second without errors', (tester) async {
      await tester.pumpWidget(_app(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
        findsOneWidget,
      );
    });
  });

  group('Stretch goals', () {
    testWidgets('A fast fling dismisses the card, a slow one springs back', (tester) async {
      await tester.pumpWidget(_app(const PhysicsDemo()));
      final card = find.byType(Card);

      await tester.fling(card, const Offset(100, 0), 300); // slow
      await tester.pumpAndSettle();
      expect(find.text('Bring back'), findsNothing);
      expect(tester.getCenter(card).dx, closeTo(400, 1)); // back in the centre

      await tester.fling(card, const Offset(200, 0), 5000); // fast
      await tester.pumpAndSettle();
      expect(find.text('Bring back'), findsOneWidget);
      expect(tester.getTopLeft(card).dx, greaterThan(800)); // off screen

      await tester.tap(find.text('Bring back'));
      await tester.pumpAndSettle();
      expect(tester.getCenter(card).dx, closeTo(400, 1));
    });

    testWidgets('Implicit-only stagger chains to 200 wide and back', (tester) async {
      await tester.pumpWidget(_app(const StaggeredImplicitDemo()));
      final box = find.byKey(const Key('stagger-implicit-box'));
      expect(tester.getSize(box).width, 50);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 200);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 50);
    });

    testWidgets('Theme toggle reveals the dark theme', (tester) async {
      await tester.pumpWidget(const MotionLabApp());
      expect(Theme.of(tester.element(find.byType(HomeScreen))).brightness, Brightness.light);

      await tester.tap(find.byIcon(Icons.dark_mode));
      // toImage runs in the engine: give it real time, then pump the reveal.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(find.byType(HomeScreen))).brightness, Brightness.dark);
      expect(find.byType(RawImage), findsNothing); // snapshot removed after the reveal
    });
  });
}
