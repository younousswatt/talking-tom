import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../economy/providers/economy_provider.dart';
import '../economy/providers/achievement_provider.dart';

class ReflexPage extends ConsumerStatefulWidget {
  const ReflexPage({super.key});

  @override
  ConsumerState<ReflexPage> createState() => _ReflexPageState();
}

class _ReflexPageState extends ConsumerState<ReflexPage> {
  final _random = Random();
  Timer? _gameTimer;
  Timer? _targetTimer;
  int _score = 0;
  int _seconds = 25;
  double _left = 0.5;
  double _top = 0.5;
  bool _playing = false;
  bool _visible = false;

  void _start() {
    _gameTimer?.cancel();
    _targetTimer?.cancel();
    setState(() {
      _score = 0;
      _seconds = 25;
      _playing = true;
      _visible = false;
    });
    _moveTarget();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _seconds--);
      if (_seconds <= 0) {
        timer.cancel();
        _targetTimer?.cancel();
        _finish();
      }
    });
  }

  void _moveTarget() {
    _targetTimer?.cancel();
    setState(() {
      _left = 0.08 + _random.nextDouble() * 0.74;
      _top = 0.12 + _random.nextDouble() * 0.62;
      _visible = true;
    });
    _targetTimer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted || !_playing) return;
      setState(() => _visible = false);
      _moveTarget();
    });
  }

  void _hitTarget() {
    if (!_playing || !_visible) return;
    setState(() {
      _score++;
      _visible = false;
    });
    _moveTarget();
  }

  Future<void> _finish() async {
    setState(() => _playing = false);
    final coins = (5 + _score * 2).clamp(5, 55);
    await ref.read(economyProvider.notifier).reward(coins, 10 + _score);
    await ref.read(achievementProvider.notifier).increment('game');
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _targetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pip Reflex')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('Score $_score'), Text('$_seconds s')],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    if (_playing && _visible)
                      Positioned(
                        left: constraints.maxWidth * _left,
                        top: constraints.maxHeight * _top,
                        child: GestureDetector(
                          onTap: _hitTarget,
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF8066),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 10,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.touch_app,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                      ),
                    if (!_playing)
                      Center(
                        child: FilledButton.icon(
                          onPressed: _start,
                          icon: const Icon(Icons.play_arrow),
                          label: Text(_score == 0 ? 'Start' : 'Play again'),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
