import 'package:flutter_test/flutter_test.dart';
import 'package:talking_tom/features/pet/models/pet_snapshot.dart';
import 'package:talking_tom/features/pet/services/pet_lifecycle.dart';
import 'package:talking_tom/features/economy/models/economy_snapshot.dart';

void main() {
  test('elapsed time decreases needs and clamps the result', () {
    final start = DateTime.utc(2026, 1, 1);
    final snapshot = PetSnapshot(
      hunger: 90,
      energy: 50,
      hygiene: 20,
      happiness: 10,
      lastUpdatedAt: start,
    );

    final updated = PetLifecycle.applyElapsed(
      snapshot,
      start.add(const Duration(hours: 2)),
    );

    expect(updated.hunger, 89);
    expect(updated.energy, 48.4);
    expect(updated.hygiene, 19.3);
    expect(updated.happiness, 9.5);
  });

  test('care changes are clamped to 0 and 100', () {
    final now = DateTime.utc(2026, 1, 1);
    final snapshot = PetSnapshot(
      hunger: 99,
      energy: 2,
      lastUpdatedAt: now,
    );

    final updated = PetLifecycle.applyCare(
      snapshot,
      now,
      hunger: 50,
      energy: -50,
      happiness: 50,
    );

    expect(updated.hunger, 100);
    expect(updated.energy, 0);
    expect(updated.happiness, 100);
  });

  test('economy snapshot derives levels and prevents invalid snapshots', () {
    const economy = EconomySnapshot(
      coins: -20,
      experience: 250,
    );
    final restored = EconomySnapshot.fromJson(economy.toJson());

    expect(restored.coins, 0);
    expect(restored.level, 2);
  });

  test('cosmetic ownership and equipped item survive JSON round trip', () {
    const economy = EconomySnapshot(
      coins: 500,
      ownedItemIds: ['collar-basic', 'hat-sun'],
      equippedItemId: 'hat-sun',
    );

    final restored = EconomySnapshot.fromJson(economy.toJson());

    expect(restored.ownedItemIds, contains('hat-sun'));
    expect(restored.equippedItemId, 'hat-sun');
  });
}
