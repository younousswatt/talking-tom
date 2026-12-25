import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const coral = Color(0xFFFF8066);
  static const teal = Color(0xFF4DB6AC);
  static const marigold = Color(0xFFFFC857);
  static const cream = Color(0xFFFFF8EE);
  static const ink = Color(0xFF263238);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.light,
      surface: cream,
    ),
    scaffoldBackgroundColor: cream,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: ink,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
