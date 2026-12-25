import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/economy_snapshot.dart';

const _economyKey = 'economy.snapshot.v1';

final economyProvider =
    AsyncNotifierProvider<EconomyController, EconomySnapshot>(
  EconomyController.new,
);

class EconomyController extends AsyncNotifier<EconomySnapshot> {
  SharedPreferences? _preferences;

  @override
  Future<EconomySnapshot> build() async {
    _preferences = await SharedPreferences.getInstance();
    final raw = _preferences?.getString(_economyKey);
    if (raw == null) {
      const fresh = EconomySnapshot();
      await _preferences?.setString(_economyKey, fresh.encode());
      return fresh;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return EconomySnapshot.fromJson(
          decoded.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
    } on FormatException {
      // Corrupt economy data falls back to a safe snapshot.
    }
    return const EconomySnapshot();
  }

  Future<void> _save(EconomySnapshot snapshot) async {
    state = AsyncData(snapshot);
    await _preferences?.setString(_economyKey, snapshot.encode());
  }

  Future<void> reward(int coins, int experience) async {
    final current = state.value;
    if (current == null) return;
    await _save(
      current.copyWith(
        coins: current.coins + coins,
        experience: current.experience + experience,
      ),
    );
  }

  Future<bool> claimDaily() async {
    final current = state.value;
    if (current == null) return false;

    final now = DateTime.now().toLocal();
    final today =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (today == current.lastDailyClaim) return false;

    var streak = current.dailyStreak + 1;
    if (current.lastDailyClaim.isNotEmpty) {
      final previous = DateTime.tryParse(current.lastDailyClaim);
      if (previous != null &&
          DateTime(now.year, now.month, now.day)
                  .difference(DateTime(previous.year, previous.month, previous.day))
                  .inDays >
              1) {
        streak = 1;
      }
    } else {
      streak = 1;
    }

    final reward = 40 + ((streak - 1) * 10).clamp(0, 60);
    await _save(
      current.copyWith(
        coins: current.coins + reward,
        experience: current.experience + 20,
        lastDailyClaim: today,
        dailyStreak: streak.clamp(0, 7),
      ),
    );
    return true;
  }

  Future<bool> purchase(String itemId, int price, int unlockLevel) async {
    final current = state.value;
    if (current == null ||
        current.ownedItemIds.contains(itemId) ||
        current.level < unlockLevel ||
        current.coins < price) {
      return false;
    }

    await _save(
      current.copyWith(
        coins: current.coins - price,
        ownedItemIds: [...current.ownedItemIds, itemId],
        equippedItemId: itemId,
      ),
    );
    return true;
  }

  Future<void> equip(String itemId) async {
    final current = state.value;
    if (current == null || !current.ownedItemIds.contains(itemId)) return;
    await _save(current.copyWith(equippedItemId: itemId));
  }
}
