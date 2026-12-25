import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/achievement_provider.dart';

class AchievementPage extends ConsumerWidget {
  const AchievementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievements = ref.watch(achievementProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: achievements.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Achievements unavailable')),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final achievement = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: achievement.complete
                      ? const Color(0xFFFFC857)
                      : const Color(0xFFE3E8EA),
                  child: Icon(
                    achievement.complete
                        ? Icons.emoji_events
                        : Icons.lock,
                  ),
                ),
                title: Text(achievement.title),
                subtitle: Text(
                  '${achievement.detail} · ${achievement.progress}/${achievement.target}',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
