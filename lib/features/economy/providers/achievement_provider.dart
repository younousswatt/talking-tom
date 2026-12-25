import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AchievementProgress {
  const AchievementProgress({
    required this.id,
    required this.title,
    required this.detail,
    required this.target,
    this.progress = 0,
  });

  final String id;
  final String title;
  final String detail;
  final int target;
  final int progress;

  bool get complete => progress >= target;
}

final achievementProvider =
    AsyncNotifierProvider<AchievementController, List<AchievementProgress>>(
  AchievementController.new,
);

class AchievementController
    extends AsyncNotifier<List<AchievementProgress>> {
  SharedPreferences? _preferences;

  static const _ids = [
    ('meal', 'First Meal', 'Complete a feeding', 1),
    ('bath', 'Fresh and Clean', 'Finish a bubble bath', 1),
    ('sleep', 'Well Rested', 'Complete a nap', 1),
    ('game', 'Game Time', 'Finish 3 mini-game rounds', 3),
    ('talk', 'Talkative', 'Repeat 5 voice recordings', 5),
  ];

  @override
  Future<List<AchievementProgress>> build() async {
    _preferences = await SharedPreferences.getInstance();
    return [
      for (final item in _ids)
        AchievementProgress(
          id: item.$1,
          title: item.$2,
          detail: item.$3,
          target: item.$4,
          progress:
              (_preferences?.getInt('achievement.${item.$1}') ?? 0)
                  .clamp(0, item.$4)
                  .toInt(),
        ),
    ];
  }

  Future<void> increment(String id) async {
    final current = state.value;
    if (current == null) return;
    final updated = <AchievementProgress>[];
    for (final achievement in current) {
      if (achievement.id != id) {
        updated.add(achievement);
        continue;
      }
      final progress =
          (achievement.progress + 1).clamp(0, achievement.target).toInt();
      await _preferences?.setInt('achievement.$id', progress);
      updated.add(
        AchievementProgress(
          id: achievement.id,
          title: achievement.title,
          detail: achievement.detail,
          target: achievement.target,
          progress: progress,
        ),
      );
    }
    state = AsyncData(updated);
  }
}
