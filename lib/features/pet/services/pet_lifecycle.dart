import '../../../core/constants/app_constants.dart';
import '../models/pet_snapshot.dart';

abstract final class PetLifecycle {
  static const hungerPerHour = 0.5;
  static const energyPerHour = 0.8;
  static const hygienePerHour = 0.35;
  static const happinessPerHour = 0.25;

  static double clampNeed(double value) {
    return value.clamp(0, AppConstants.maxNeed).toDouble();
  }

  static PetSnapshot applyElapsed(
    PetSnapshot snapshot,
    DateTime now, {
    bool sleeping = false,
  }) {
    final elapsed = now
        .toUtc()
        .difference(snapshot.lastUpdatedAt.toUtc())
        .inSeconds
        .clamp(0, AppConstants.maxOfflineHours * 3600)
        .toDouble();
    final hours = elapsed / 3600;

    final energyChange = sleeping ? 4.0 : -energyPerHour;
    return snapshot.copyWith(
      hunger: clampNeed(snapshot.hunger - hungerPerHour * hours),
      energy: clampNeed(snapshot.energy + energyChange * hours),
      hygiene: clampNeed(snapshot.hygiene - hygienePerHour * hours),
      happiness: clampNeed(snapshot.happiness - happinessPerHour * hours),
      lastUpdatedAt: now.toUtc(),
    );
  }

  static PetSnapshot applyCare(
    PetSnapshot snapshot,
    DateTime now, {
    double hunger = 0,
    double energy = 0,
    double hygiene = 0,
    double happiness = 0,
  }) {
    return snapshot.copyWith(
      hunger: clampNeed(snapshot.hunger + hunger),
      energy: clampNeed(snapshot.energy + energy),
      hygiene: clampNeed(snapshot.hygiene + hygiene),
      happiness: clampNeed(snapshot.happiness + happiness),
      lastUpdatedAt: now.toUtc(),
    );
  }
}
