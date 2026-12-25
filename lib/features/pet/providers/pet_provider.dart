import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pet_snapshot.dart';
import '../services/pet_lifecycle.dart';
import '../services/pet_repository.dart';

final petRepositoryProvider = Provider<Future<PetRepository>>((ref) {
  return PetRepository.create();
});

final petProvider = AsyncNotifierProvider<PetController, PetSnapshot>(
  PetController.new,
);

class PetController extends AsyncNotifier<PetSnapshot> {
  PetRepository? _repository;
  Timer? _activeDecayTimer;

  @override
  Future<PetSnapshot> build() async {
    final repository = await ref.watch(petRepositoryProvider);
    _repository = repository;

    final now = DateTime.now().toUtc();
    final snapshot = PetLifecycle.applyElapsed(
      repository.load(),
      now,
    );
    await repository.save(snapshot);

    _activeDecayTimer?.cancel();
    _activeDecayTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => tick(),
    );
    ref.onDispose(() => _activeDecayTimer?.cancel());
    return snapshot;
  }

  Future<void> save(PetSnapshot snapshot) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository?.save(snapshot);
      return snapshot;
    });
  }

  Future<void> tick() async {
    final current = state.value;
    if (current == null) return;
    final updated = PetLifecycle.applyElapsed(
      current,
      DateTime.now().toUtc(),
    );
    await _repository?.save(updated);
    state = AsyncData(updated);
  }

  Future<void> resume() async {
    final current = state.value;
    if (current == null) return;
    final updated = PetLifecycle.applyElapsed(
      current,
      DateTime.now().toUtc(),
    );
    await _repository?.save(updated);
    state = AsyncData(updated);
  }

  Future<void> applyCare({
    double hunger = 0,
    double energy = 0,
    double hygiene = 0,
    double happiness = 0,
  }) async {
    final current = state.value;
    if (current == null) return;
    final updated = PetLifecycle.applyCare(
      current,
      DateTime.now().toUtc(),
      hunger: hunger,
      energy: energy,
      hygiene: hygiene,
      happiness: happiness,
    );
    await save(updated);
  }
}
