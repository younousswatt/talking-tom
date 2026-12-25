import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../economy/providers/economy_provider.dart';
import '../economy/providers/achievement_provider.dart';

class RunnerPage extends ConsumerStatefulWidget {
  const RunnerPage({super.key});

  @override
  ConsumerState<RunnerPage> createState() => _RunnerPageState();
}

class _RunnerPageState extends ConsumerState<RunnerPage> {
  Timer? _timer;
  double _jump = 0;
  double _obstacleX = 1;
  int _score = 0;
  bool _playing = false;
  bool _rewarded = false;

  void _start() {
    _timer?.cancel();
    setState(() {
      _jump = 0;
      _obstacleX = 1;
      _score = 0;
      _playing = true;
      _rewarded = false;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted || !_playing) return;
      setState(() {
        _obstacleX -= 0.012;
        _jump = max(0, _jump - 0.025);
        if (_obstacleX < -0.1) {
          _obstacleX = 1;
          _score++;
        }
        if (_obstacleX < 0.32 &&
            _obstacleX > 0.12 &&
            _jump < 0.22) {
          _end();
        }
      });
    });
  }

  void _jumpNow() {
    if (_playing) {
      setState(() => _jump = 0.5);
    }
  }

  Future<void> _end() async {
    _timer?.cancel();
    setState(() => _playing = false);
    if (_rewarded) return;
    _rewarded = true;
    final coins = (5 + _score ~/ 3).clamp(5, 35);
    await ref.read(economyProvider.notifier).reward(coins, 5 + _score);
    await ref.read(achievementProvider.notifier).increment('game');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Toy Dash')),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _playing ? _jumpNow : null,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Score $_score',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final ground = constraints.maxHeight - 92;
                  final jumpPixels = _jump * ground * 0.55;
                  final obstaclePixels =
                      _obstacleX * (constraints.maxWidth - 42);
                  return Stack(
                    children: [
                      Positioned(
                        left: 24,
                        top: ground - jumpPixels,
                        child: const Icon(
                          Icons.pets,
                          size: 62,
                          color: Color(0xFFE99A5B),
                        ),
                      ),
                      Positioned(
                        left: obstaclePixels,
                        top: ground,
                        child: Container(
                          width: 42,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4DB6AC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.toys,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 32,
                        child: Container(
                          height: 10,
                          color: const Color(0xFF263238),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            if (!_playing)
              Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: FilledButton.icon(
                  onPressed: _start,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(_score == 0 ? 'Start' : 'Run again'),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(bottom: 28),
                child: Text('Tap anywhere to jump'),
              ),
          ],
        ),
      ),
    );
  }
}
