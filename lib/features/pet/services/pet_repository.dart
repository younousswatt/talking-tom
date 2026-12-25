import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../models/pet_snapshot.dart';

class PetRepository {
  PetRepository(this._preferences);

  final SharedPreferences _preferences;

  static Future<PetRepository> create() async {
    return PetRepository(await SharedPreferences.getInstance());
  }

  PetSnapshot load() {
    final raw = _preferences.getString(AppConstants.petSnapshotKey);
    if (raw == null) {
      return PetSnapshot(lastUpdatedAt: DateTime.now().toUtc());
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return PetSnapshot.fromJson(
          decoded.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
    } on FormatException {
      // Invalid persisted data falls back to a fresh, safe snapshot.
    }

    return PetSnapshot(lastUpdatedAt: DateTime.now().toUtc());
  }

  Future<void> save(PetSnapshot snapshot) {
    return _preferences.setString(
      AppConstants.petSnapshotKey,
      snapshot.encode(),
    );
  }
}
