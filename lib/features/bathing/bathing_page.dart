import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../economy/providers/economy_provider.dart';
import '../economy/providers/achievement_provider.dart';
import '../pet/animations/pet_action.dart';
import '../pet/providers/pet_provider.dart';
import '../pet/widgets/animated_pip.dart';

class BathingPage extends ConsumerStatefulWidget {
  const BathingPage({super.key});

  @override
  ConsumerState<BathingPage> createState() => _BathingPageState();
}

class _BathingPageState extends ConsumerState<BathingPage> {
  int _cleanProgress = 0;
  bool _completed = false;

  void _scrub() {
    if (_completed) return;
    setState(() {
      _cleanProgress = (_cleanProgress + 10).clamp(0, 100);
      if (_cleanProgress == 100) {
        _completed = true;
        ref.read(petProvider.notifier).applyCare(
              hygiene: 100,
              happiness: 12,
            );
        ref.read(economyProvider.notifier).reward(15, 20);
        ref.read(achievementProvider.notifier).increment('bath');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bubble Bath')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: LinearProgressIndicator(
              value: _cleanProgress / 100,
              minHeight: 12,
              color: const Color(0xFF64B5F6),
              borderRadius: BorderRadius.circular(8),
              backgroundColor: const Color(0x1A263238),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onPanUpdate: (_) => _scrub(),
              onTap: _scrub,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: AnimatedPip(action: PetAction.bathe),
                  ),
                  for (var i = 0; i < 12; i++)
                    Positioned(
                      left: 30.0 + (i * 29) % 260,
                      top: 50.0 + (i * 47) % 280,
                      child: Opacity(
                        opacity: _completed ? 0.15 : 0.75,
                        child: Container(
                          width: 20 + (i % 3) * 8,
                          height: 20 + (i % 3) * 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0x88BFE9F5),
                            border: Border.all(
                              color: const Color(0xCC64B5F6),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              children: [
                Text(
                  _completed
                      ? 'Pip is sparkling clean!'
                      : 'Tap or scrub to wash Pip',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _completed ? () => Navigator.of(context).pop() : _scrub,
                  child: Text(_completed ? 'Done' : 'Scrub'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
