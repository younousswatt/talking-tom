import 'package:material_ui/material_ui.dart';

class PetAppearance {
  const PetAppearance({
    this.fur = const Color(0xFFE99A5B),
    this.belly = const Color(0xFFFFDFC2),
    this.furDark = const Color(0xFFC96F45),
    this.accent = const Color(0xFF4DB6AC),
  });

  final Color fur;
  final Color belly;
  final Color furDark;
  final Color accent;

  PetAppearance copyWith({
    Color? fur,
    Color? belly,
    Color? furDark,
    Color? accent,
  }) {
    return PetAppearance(
      fur: fur ?? this.fur,
      belly: belly ?? this.belly,
      furDark: furDark ?? this.furDark,
      accent: accent ?? this.accent,
    );
  }
}
