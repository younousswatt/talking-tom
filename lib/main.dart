import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/bathing/bathing_page.dart';
import 'features/economy/achievement_page.dart';
import 'features/economy/providers/achievement_provider.dart';
import 'features/economy/providers/economy_provider.dart';
import 'features/economy/shop_page.dart';
import 'features/feeding/feeding_sheet.dart';
import 'features/minigames/minigames_page.dart';
import 'features/pet/animations/pet_action.dart';
import 'features/pet/models/pet_snapshot.dart';
import 'features/pet/models/pet_appearance.dart';
import 'features/pet/providers/pet_provider.dart';
import 'features/pet/widgets/animated_pip.dart';
import 'features/talking/talking_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyTalkingPetApp()));
}

class MyTalkingPetApp extends StatelessWidget {
  const MyTalkingPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Talking Pet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const PetBootstrapPage(),
    );
  }
}

class PetBootstrapPage extends ConsumerStatefulWidget {
  const PetBootstrapPage({super.key});

  @override
  ConsumerState<PetBootstrapPage> createState() => _PetBootstrapPageState();
}

class _PetBootstrapPageState extends ConsumerState<PetBootstrapPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      final pet = ref.read(petProvider).value;
      if (pet != null) {
        ref.read(petProvider.notifier).save(pet);
      }
    } else if (state == AppLifecycleState.resumed) {
      ref.read(petProvider.notifier).resume();
    }
  }

  @override
  Widget build(BuildContext context) {
    final petState = ref.watch(petProvider);

    return Scaffold(
      body: SafeArea(
        child: petState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Pip could not be loaded. Please restart the app.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (pet) => _PipCharacterPage(pet: pet),
        ),
      ),
    );
  }
}

class _PipCharacterPage extends ConsumerStatefulWidget {
  const _PipCharacterPage({required this.pet});

  final PetSnapshot pet;

  @override
  ConsumerState<_PipCharacterPage> createState() => _PipCharacterPageState();
}

class _PipCharacterPageState extends ConsumerState<_PipCharacterPage> {
  PetAction _action = PetAction.idle;

  Future<void> _performCare(
    PetAction action, {
    double hunger = 0,
    double energy = 0,
    double hygiene = 0,
    double happiness = 0,
  }) async {
    setState(() => _action = action);
    await ref.read(petProvider.notifier).applyCare(
          hunger: hunger,
          energy: energy,
          hygiene: hygiene,
          happiness: happiness,
        );
    await ref.read(economyProvider.notifier).reward(5, 10);
    if (action == PetAction.eat) {
      await ref.read(achievementProvider.notifier).increment('meal');
    } else if (action == PetAction.sleep) {
      await ref.read(achievementProvider.notifier).increment('sleep');
    }
  }

  @override
  Widget build(BuildContext context) {
    final economyState = ref.watch(economyProvider);
    final coins = economyState.value?.coins ?? 120;
    final level = economyState.value?.level ?? 1;
    final equipped = economyState.value?.equippedItemId ?? 'collar-basic';
    final appearance = PetAppearance(
      accent: switch (equipped) {
        'glasses-coral' => const Color(0xFFFF8066),
        'hat-sun' => const Color(0xFFFFC857),
        'hat-party' => const Color(0xFF9C7BE8),
        _ => const Color(0xFF4DB6AC),
      },
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.pet.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const Icon(Icons.monetization_on, color: AppTheme.marigold),
              const SizedBox(width: 4),
              Text('$coins'),
              const SizedBox(width: 10),
              Text(
                'Lv.$level',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 420;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatusBar(
                    label: 'Hunger',
                    value: widget.pet.hunger,
                    color: AppTheme.coral,
                    compact: compact,
                  ),
                  _StatusBar(
                    label: 'Energy',
                    value: widget.pet.energy,
                    color: AppTheme.marigold,
                    compact: compact,
                  ),
                  _StatusBar(
                    label: 'Clean',
                    value: widget.pet.hygiene,
                    color: const Color(0xFF64B5F6),
                    compact: compact,
                  ),
                  _StatusBar(
                    label: 'Happy',
                    value: widget.pet.happiness,
                    color: AppTheme.teal,
                    compact: compact,
                  ),
                ],
              );
            },
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5E7D2),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 18,
                  bottom: 18,
                  child: Icon(
                    Icons.chair_alt,
                    size: 62,
                    color: AppTheme.coral.withValues(alpha: 0.45),
                  ),
                ),
                Positioned(
                  right: 18,
                  top: 22,
                  child: Icon(
                    Icons.toys,
                    size: 48,
                    color: AppTheme.teal.withValues(alpha: 0.55),
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _action = PetAction.pet),
                    onDoubleTap: () =>
                        setState(() => _action = PetAction.laugh),
                    child: AnimatedPip(
                      action: _action,
                      appearance: appearance,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
              children: [
                _RoomAction(
                  icon: Icons.restaurant,
                  label: 'Feed',
                  onTap: () async {
                    final item = await showFeedingSheet(context);
                    if (item == null) return;
                    await _performCare(
                      PetAction.eat,
                      hunger: item.hunger,
                      happiness: item.happiness,
                    );
                  },
                ),
                _RoomAction(
                  icon: Icons.bedtime,
                  label: 'Sleep',
                  onTap: () => _performCare(
                    PetAction.sleep,
                    energy: 28,
                    hunger: -4,
                  ),
                ),
                _RoomAction(
                  icon: Icons.shower,
                  label: 'Bath',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BathingPage(),
                      ),
                    );
                  },
                ),
                _RoomAction(
                  icon: Icons.bathtub,
                  label: 'Bathroom',
                  onTap: () => _performCare(
                    PetAction.bathroom,
                    hygiene: 12,
                    happiness: 3,
                  ),
                ),
                _RoomAction(
                  icon: Icons.record_voice_over,
                  label: 'Talk',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TalkingPage(),
                      ),
                    );
                  },
                ),
                _RoomAction(
                  icon: Icons.store,
                  label: 'Shop',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ShopPage(),
                      ),
                    );
                  },
                ),
                _RoomAction(
                  icon: Icons.emoji_events,
                  label: 'Goals',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AchievementPage(),
                      ),
                    );
                  },
                ),
                _RoomAction(
                  icon: Icons.sports_esports,
                  label: 'Games',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MiniGamesPage(),
                      ),
                    );
                  },
                ),
              ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.label,
    required this.value,
    required this.color,
    required this.compact,
  });

  final String label;
  final double value;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 78.0 : 92.0;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label ${value.round()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 7,
              backgroundColor: const Color(0x1A263238),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomAction extends StatelessWidget {
  const _RoomAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.teal),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
