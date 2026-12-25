import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../economy/providers/economy_provider.dart';
import '../economy/providers/achievement_provider.dart';

class ArcadePage extends ConsumerStatefulWidget {
  const ArcadePage({super.key});

  @override
  ConsumerState<ArcadePage> createState() => _ArcadePageState();
}

class _ArcadePageState extends ConsumerState<ArcadePage> {
  final _random = Random();
  Timer? _timer;
  int _score = 0;
  int _targetIndex = 0;
  int _seconds = 20;
  bool _playing = false;

  static const _colors = [
    Color(0xFFFF8066),
    Color(0xFF4DB6AC),
    Color(0xFFFFC857),
  ];

  void _start() {
    _timer?.cancel();
    setState(() {
      _score = 0;
      _seconds = 20;
      _targetIndex = _random.nextInt(_colors.length);
      _playing = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _seconds--);
      if (_seconds <= 0) {
        timer.cancel();
        _finish();
      }
    });
  }

  Future<void> _finish() async {
    setState(() => _playing = false);
    final coins = (5 + _score * 2).clamp(5, 50);
    await ref.read(economyProvider.notifier).reward(coins, 10 + _score);
    await ref.read(achievementProvider.notifier).increment('game');
  }

  void _tapColor(int index) {
    if (!_playing) return;
    setState(() {
      if (index == _targetIndex) {
        _score++;
        _targetIndex = _random.nextInt(_colors.length);
      } else {
        _score = max(0, _score - 1);
        _targetIndex = _random.nextInt(_colors.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Color Catch')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Score $_score'),
                Text('$_seconds s'),
              ],
            ),
            const SizedBox(height: 36),
            if (_playing)
              Column(
                children: [
                  const Text('Tap this color'),
                  const SizedBox(height: 12),
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      color: _colors[_targetIndex],
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  Wrap(
                    spacing: 14,
                    children: [
                      for (var i = 0; i < _colors.length; i++)
                        GestureDetector(
                          onTap: () => _tapColor(i),
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              color: _colors[i],
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              )
            else
              Expanded(
                child: Center(
                  child: FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(_score == 0 ? 'Start' : 'Play again'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
