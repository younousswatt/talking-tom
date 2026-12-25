import 'dart:convert';

class PetSnapshot {
  const PetSnapshot({
    this.petId = 'pip',
    this.name = 'Pip',
    this.hunger = 78,
    this.energy = 82,
    this.hygiene = 72,
    this.happiness = 86,
    required this.lastUpdatedAt,
  });

  final String petId;
  final String name;
  final double hunger;
  final double energy;
  final double hygiene;
  final double happiness;
  final DateTime lastUpdatedAt;

  PetSnapshot copyWith({
    String? petId,
    String? name,
    double? hunger,
    double? energy,
    double? hygiene,
    double? happiness,
    DateTime? lastUpdatedAt,
  }) {
    return PetSnapshot(
      petId: petId ?? this.petId,
      name: name ?? this.name,
      hunger: hunger ?? this.hunger,
      energy: energy ?? this.energy,
      hygiene: hygiene ?? this.hygiene,
      happiness: happiness ?? this.happiness,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'petId': petId,
      'name': name,
      'hunger': hunger,
      'energy': energy,
      'hygiene': hygiene,
      'happiness': happiness,
      'lastUpdatedAt': lastUpdatedAt.toUtc().toIso8601String(),
    };
  }

  factory PetSnapshot.fromJson(Map<String, dynamic> json) {
    return PetSnapshot(
      petId: json['petId'] is String ? json['petId'] as String : 'pip',
      name: json['name'] is String ? json['name'] as String : 'Pip',
      hunger: _readNeed(json['hunger'], 78),
      energy: _readNeed(json['energy'], 82),
      hygiene: _readNeed(json['hygiene'], 72),
      happiness: _readNeed(json['happiness'], 86),
      lastUpdatedAt: _readDate(json['lastUpdatedAt']),
    );
  }

  String encode() => jsonEncode(toJson());

  static double _readNeed(dynamic value, double fallback) {
    if (value is num) {
      return value.toDouble().clamp(0, 100).toDouble();
    }
    return fallback;
  }

  static DateTime _readDate(dynamic value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed.toUtc();
      }
    }
    return DateTime.now().toUtc();
  }
}
