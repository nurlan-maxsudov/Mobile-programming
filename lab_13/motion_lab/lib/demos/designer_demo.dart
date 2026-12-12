import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

// Two Lottie controllers, so TickerProviderStateMixin.
class _DesignerDemoState extends State<DesignerDemo> with TickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this); // 5.

  // T18: a Lottie heart used as a like button.
  late final AnimationController _heart = AnimationController(vsync: this);
  bool _liked = false;

  // T19: the Rive state machine and its trigger input.
  StateMachineController? _riveController;
  SMITrigger? _bump;

  @override
  void dispose() {
    _lottie.dispose();
    _heart.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    _liked ? _heart.forward() : _heart.reverse();
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null) return;
    artboard.addController(controller);
    _riveController = controller;
    _bump = controller.findInput<bool>('bump') as SMITrigger?;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          Lottie.asset(
            'assets/lottie/success.json',
            controller: _lottie,
            height: 200,
            onLoaded: (composition) {
              _lottie
                ..duration = composition.duration // 6.
                ..forward();
            },
          ),
          FilledButton(onPressed: () => _lottie.forward(from: 0), child: const Text('Play again')),
          const SizedBox(height: 24),
          const Text('Lottie like button: tap to like, tap again to unlike'),
          Center(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/heart.json',
                controller: _heart,
                height: 160,
                onLoaded: (composition) => _heart.duration = composition.duration,
              ),
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Not liked')),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv', // 7.
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          FilledButton.icon(
            onPressed: () => _bump?.fire(),
            icon: const Icon(Icons.terrain),
            label: const Text('Bump (fire the Rive trigger)'),
          ),
        ],
      ),
    );
  }
}
