import 'dart:convert';

class EconomySnapshot {
  const EconomySnapshot({
    this.coins = 120,
    this.experience = 0,
    this.ownedItemIds = const ['collar-basic'],
    this.equippedItemId = 'collar-basic',
    this.lastDailyClaim = '',
    this.dailyStreak = 0,
  });

  final int coins;
  final int experience;
  final List<String> ownedItemIds;
  final String equippedItemId;
  final String lastDailyClaim;
  final int dailyStreak;

  int get level {
    var level = 1;
    var total = 0;
    while (total + level * 100 <= experience) {
      total += level * 100;
      level++;
    }
    return level;
  }

  EconomySnapshot copyWith({
    int? coins,
    int? experience,
    List<String>? ownedItemIds,
    String? equippedItemId,
    String? lastDailyClaim,
    int? dailyStreak,
  }) {
    return EconomySnapshot(
      coins: coins ?? this.coins,
      experience: experience ?? this.experience,
      ownedItemIds: ownedItemIds ?? this.ownedItemIds,
      equippedItemId: equippedItemId ?? this.equippedItemId,
      lastDailyClaim: lastDailyClaim ?? this.lastDailyClaim,
      dailyStreak: dailyStreak ?? this.dailyStreak,
    );
  }

  Map<String, dynamic> toJson() => {
        'coins': coins,
        'experience': experience,
        'ownedItemIds': ownedItemIds,
        'equippedItemId': equippedItemId,
        'lastDailyClaim': lastDailyClaim,
        'dailyStreak': dailyStreak,
      };

  String encode() => jsonEncode(toJson());

  factory EconomySnapshot.fromJson(Map<String, dynamic> json) {
    return EconomySnapshot(
      coins: _readInt(json['coins'], 120).clamp(0, 999999999).toInt(),
      experience: _readInt(json['experience'], 0).clamp(0, 999999999).toInt(),
      ownedItemIds: json['ownedItemIds'] is List
          ? (json['ownedItemIds'] as List)
              .whereType<String>()
              .toSet()
              .toList()
          : const ['collar-basic'],
      equippedItemId: json['equippedItemId'] is String
          ? json['equippedItemId'] as String
          : 'collar-basic',
      lastDailyClaim:
          json['lastDailyClaim'] is String ? json['lastDailyClaim'] as String : '',
      dailyStreak: _readInt(json['dailyStreak'], 0).clamp(0, 7),
    );
  }

  static int _readInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }
}
