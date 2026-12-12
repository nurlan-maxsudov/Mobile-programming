# Motion Lab — Lab 13 notes

## Assets: source and licence

| File | Used in | Source | Licence |
|---|---|---|---|
| `assets/lottie/success.json` | 7 · Lottie / Rive (sample 5.2) | `check_pop.json` from the example assets of the `lottie` Flutter package: <https://github.com/xvrh/lottie-flutter/tree/master/example/assets/lottiefiles> (originally a LottieFiles community animation) | MIT (lottie-flutter repository) |
| `assets/lottie/heart.json` | 7 · Lottie like button (T18) | `TwitterHeartButton.json` from the same repository: <https://github.com/xvrh/lottie-flutter/blob/master/example/assets/TwitterHeartButton.json> | MIT (lottie-flutter repository) |
| `assets/rive/vehicles.riv` | 7 · Rive state machine (T19) | `vehicles.riv` from the example assets of the `rive` package 0.13.20: <https://github.com/rive-app/rive-flutter/tree/master/example/assets>. State machine `bumpy`, trigger input `bump` | MIT, © 2020 Rive |

---

## Part 1 · Setup

**Decision tree, first question.** "Is my animation more like a drawing?" If yes, use a designer tool (Lottie, Rive) or a `CustomPainter`. If no, the next questions pick implicit or explicit widgets.

**Three rows that use a controller without you creating one.**
- 3 · Pre-canned: `OpenContainer` and `PageTransitionSwitcher` create their own.
- 8 · Shared element: a `Hero` flies on the route's transition controller.
- 10 · Animated list: `AnimatedList` creates one controller per inserted or removed item.

**`timeDilation = 5.0`.** Animations I did not write also slowed down: the `MaterialPageRoute` push/pop page transition, the ink ripple on the list tiles, and the back-button transition.

## Part 2 · Implicit and tween

**T4: `Curves.easeOutBack`.** The running icon goes slightly past its target, then settles back. The motion gets a small springy overshoot.

**T5: removing `ValueKey(count)`.** `AnimatedSwitcher` compares the old and new child by type and key. With no key, `Text('1')` and `Text('2')` count as the same widget. The number changes instantly, with no fade or scale. The key makes each number a new child, which starts the transition.

**T6: two quick taps on the FAB.** The box turns around smoothly from the size it has at that moment. It does not jump or restart. An implicit animation always starts from the value currently on screen.

**`begin: 0.5`.** `begin` is used only on the first build. When the screen opens, the logo animates from 0.5 to the end value (0). After that, `begin` is ignored: every new `end` animates from the current value.

**Curve that overshoots.** `Curves.elasticOut` goes past 1.0 and comes back (`bounceOut` stays at or below 1.0). It is still a tween between two values. The curve only bends time: t goes above 1, and the tween extrapolates linearly from `begin` and `end`.

## Part 3 · Explicit, staggered and physics

**Repeat, then no `_controller.dispose()`.** On going back, the console shows:
`_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker.`
followed by "…created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active." The cause is the controller created with `vsync: this` in `_ExplicitDemoState`. Nothing ever disposes it, because `dispose()` no longer calls `_controller.dispose()`.

**`damping: 12` vs `damping: 30`.** With 12 the card overshoots the centre and wobbles a few times. With 30 it slides back slowly and stops without passing the centre. Critical damping = 2 × √(180 × 1) ≈ **26.8**. Any damping ≥ 26.8 gives no overshoot.

**Overlapping parts of the staggered animation.** Width (0.25–0.6) and border radius (0.5–0.8) run together between 0.5 and 0.6. Radius and colour (0.75–1.0) also overlap, between 0.75 and 0.8. A strict sequence: opacity `0.0–0.25`, width `0.25–0.5`, radius `0.5–0.75`, colour `0.75–1.0`.

**`AnimatedBuilder` vs `setState` in `addListener`.** `setState` re-runs the whole `build` of the State on every frame: Scaffold, AppBar, buttons, everything. `AnimatedBuilder` listens to the animation itself and re-runs only its `builder`, so only that small subtree is rebuilt.

## Part 4 · Hero, Material motion and lists

**Two Heroes with the same tag on one screen.** No error while the screen is only shown. When navigation starts a flight (push or pop), an assertion fails: "There are multiple heroes that share the same tag within a subtree."

**Why `removeItem` needs a builder.** The data is already removed from `_items`, but the row must stay on screen while it fades and shrinks. The list cannot look the item up any more, so you give it the widget for those last frames.

**FadeThrough or SharedAxis.** `SharedAxisTransition` tells the user that the screens sit next to each other in space (step 1, step 2, step 3). I use it for the onboarding steps. `FadeThroughTransition` is for unrelated screens, such as the Inbox/Starred bottom-navigation tabs.

**T14: list vs grid (the grid toggle on the shopping list).** Changes in code:
- a `GlobalKey<AnimatedGridState>` next to the list key;
- `AnimatedGrid` needs a `gridDelegate` (2 columns, `childAspectRatio`);
- `insertItem`/`removeItem` go through small helpers that call the right state, because the two states have no shared public type.

The item builders and the data stay the same.

## Part 5 · Custom and designer-made

**Remove `super(repaint: progress)`.** The wave and the dots freeze after the first paint. Changing `shouldRepaint` to `true` does not help. `shouldRepaint` is called only when the widget is rebuilt with a new painter object. Animation ticks do not rebuild the widget, so it is never asked.

**Lottie `fr`, `ip`, `op`.**
- `heart.json`: fr = 60, ip = 0, op = 116, so (116 − 0) / 60 = **1.93 s**.
- `success.json`: fr = 60, ip = 0, op = 43, so 43 / 60 = **0.72 s**.

`composition.duration` gives the same values, because it is computed as (op − ip) / fr.

**Rive can, Lottie cannot.** A Rive state machine has inputs (bool, number, trigger) and listeners. The file itself decides which animation to play next when an input changes or the pointer hovers or taps, and it blends between states. A Lottie file is one fixed timeline that you can only play, reverse or seek.

**CustomPainter vs Lottie.** Use a `CustomPainter` in these cases:
- the shape is simple: a few lines of code instead of a JSON file of tens of KB;
- it must follow theme colours, including dark mode;
- it is drawn from data (progress percentage, chart values, a live sine phase).

Lottie is better for complex illustrated motion made by a designer.

---

## Checkpoint questions

### 1. Trace one frame of the explicit demo

1. **Screen refresh (vsync)**: the engine calls `SchedulerBinding.handleBeginFrame`.
2. **`Ticker`**: created by `SingleTickerProviderStateMixin.createTicker` when the controller is built with `vsync: this`, in `lib/demos/explicit_demo.dart` (`_ExplicitDemoState`). The ticker gets the frame time and calls back the controller.
3. **`AnimationController`** (`lib/demos/explicit_demo.dart`, field `_controller`): turns elapsed time into a linear value between 0 and 1 and notifies its listeners.
4. **`CurvedAnimation`** (`lib/demos/explicit_demo.dart`, field `_turns`): reads the controller's value and returns `Curves.easeInOut.transform(value)`.
5. **`RotationTransition`** (created in `build` of `explicit_demo.dart`): an `AnimatedWidget` that listens to `_turns`. On each change it marks itself dirty and rebuilds into a `Transform` with the new angle.
6. **Render object**: the `Transform` widget updates its `RenderTransform` with the new matrix and marks it for paint. The framework creates it in Flutter's `widgets/basic.dart`. On paint, the `FlutterLogo` is drawn rotated.

### 2. Implicit or explicit
- **Implicit**: `4 · Implicit` (`ImplicitDemo`). The box only switches between two states (small/big) on a tap. I set the end value and the widget does the rest.
- **Explicit**: `5 · Explicit` (`ExplicitDemo`). I need forward, reverse, repeat, stop and scrubbing with a slider, which only a controller gives.
- **When to switch to explicit**: when the animation must repeat forever, start without a state change, be paused or scrubbed, report its status, or drive several properties in a staggered way. Go back to implicit when it is a plain "animate to this new value" change.

### 3. Tween vs Curve
A **Tween** decides *which* values: the range from `begin` to `end`. A **Curve** decides *how fast* the animation moves through that range over time. For `Tween<double>(begin: 100, end: 200)` at half the duration:
- `Curves.linear` gives **150**.
- `Curves.easeIn` gives a **smaller** value: about 0.315 of the range, so ≈ 131. easeIn starts slowly and is still behind at the halfway point.

### 4. What Hero and AnimatedList need
- **Hero** needs a `Hero` with the **same `tag`** on the old route and the new route, and the tag must be unique within each route.
  - Tag missing or different: no flight, the widget simply appears on the new page.
  - Tag used twice on one route: assertion error when the flight starts.
- **AnimatedList** needs an `insertItem`/`removeItem` call, **with the same index**, for every change to the data list. It reaches the list through its `GlobalKey`.
  - Call missing: the list's own item count disagrees with the data, so it shows wrong items or throws a `RangeError` (index out of range), and the change is not animated.

### 5. Why dispose, and why `vsync`
- **Dispose**: every `AnimationController` owns a `Ticker`. Without `dispose()`, the State is gone but its ticker is still registered.
  - In debug: "…was disposed with an active Ticker".
  - In release: a leak. The ticker keeps firing callbacks into a dead State, which wastes CPU and battery and can call `setState()` after dispose.
- **`vsync`**: it ties the ticker to the screen refresh and to `TickerMode`. Animations on screens that are not visible (a route behind another, an off-screen tab) are muted.
  - Without it, hidden animations keep running and use CPU and battery for frames nobody sees.
  - With it, the controller ticks exactly once per displayed frame instead of on its own timer.

---

## Stretch goals

### 1. Fling to dismiss (`lib/demos/physics_demo.dart`)
On release, the drag velocity is converted to Alignment units per second. A `FrictionSimulation(0.05, 0, 1)` travels `v / -ln(0.05) ≈ 0.33 · v` in total, so the end point is known before it starts.
- If that end point is past ±3 (fully off screen), the card flies off with the friction simulation, and a **Bring back** button appears.
- Otherwise the old `SpringSimulation` pulls it back to the centre.

**Bring back** springs the card from off screen to the centre. Both simulations run on the same unbounded controller.

### 2. Circular theme reveal (`lib/widgets/theme_reveal.dart`, toggle in the home app bar)
1. `RepaintBoundary.toImage` captures the whole app in the old theme.
2. The theme mode changes underneath. The `MaterialApp` cross-fade is off: `themeAnimationDuration: Duration.zero`.
3. The captured image lies on top, clipped by a `ClipPath`: the screen rectangle minus a circle, using `PathFillType.evenOdd`.
4. An explicit `AnimationController` (700 ms, `easeInOutCubic`) grows the circle from the tapped point to the farthest corner. This reveals the new theme, and then the image is dropped.

A `Listener` records the pointer-down position without taking the tap away from the `IconButton`.

### 3. Implicit only (`lib/demos/staggered_implicit_demo.dart`)
The same four stages (opacity, width, radius, colour) without a controller: `AnimatedOpacity`, then `AnimatedContainer`, then `TweenAnimationBuilder<BorderRadius?>`, then `TweenAnimationBuilder<Color?>`. Each `onEnd` moves a `_step` counter on, which starts the next stage. Reverse walks the counter back down.

**Which is easier to change?** The `Interval` version.
- All the timing is in one place, as fractions of one duration. Overlaps are free: radius and width overlap just by giving them overlapping intervals.
- With the implicit chain, stages can only run strictly one after another. Overlapping would need extra timers.
- `reverse()`, scrubbing and the status come free with a controller. The chain needs its own direction flag and `onEnd` bookkeeping.
- Adding a stage to the chain means renumbering the steps.

The implicit version only wins when each stage is a separate, independent reaction to state.

### 4. Frame budget (wave demo, `6 · Custom`)
Code change: `RepaintBoundary` around the wave `CustomPaint` and around the dots in `lib/demos/custom_demo.dart`.
- Without it, every tick marks the whole route's layer for paint: the ring, text and app bar are repainted with the wave.
- With it, only the wave's own layer is repainted.

Measured in DevTools → Performance, `flutter run --profile`, 10 s recording:

| | Avg build (ms/frame) | Avg raster (ms/frame) |
|---|---|---|
| Without `RepaintBoundary` | TODO | TODO |
| With `RepaintBoundary` | TODO | TODO |
