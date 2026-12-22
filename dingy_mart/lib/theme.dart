import 'package:material_ui/material_ui.dart';

abstract final class ShopColors {
  static const indigo = Color(0xFF303F9F);
  static const ink = Color(0xFF1A1F45);
  static const muted = Color(0xFF5C6285);
  static const yellow = Color(0xFFFFD93B);
  static const sale = Color(0xFFC62828);
  static const line = Color(0xFFE1E4F3);
  static const wash = Color(0xFFF3F4FC);
}

ThemeData shopTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: ShopColors.indigo,
    primary: ShopColors.indigo,
    onSurface: ShopColors.ink,
    onSurfaceVariant: ShopColors.muted,
    surface: Colors.white,
    error: ShopColors.sale,
  );
  final base = ThemeData(colorScheme: scheme, fontFamily: 'Poppins');
  TextStyle bold(TextStyle? style, double size) => style!.copyWith(
    fontSize: size,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  final text = base.textTheme.copyWith(
    headlineMedium: bold(base.textTheme.headlineMedium, 28),
    headlineSmall: bold(base.textTheme.headlineSmall, 23),
    titleLarge: bold(base.textTheme.titleLarge, 19),
    titleMedium: bold(base.textTheme.titleMedium, 16),
  );
  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  const buttonText = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: Colors.white,
    dividerTheme: const DividerThemeData(color: ShopColors.line, space: 1),
    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: ShopColors.indigo,
      titleTextStyle: text.titleLarge!.copyWith(color: ShopColors.indigo),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: ShopColors.wash,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: buttonShape,
        side: const BorderSide(color: ShopColors.indigo),
        textStyle: buttonText,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: ShopColors.wash,
      border: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ShopColors.indigo, width: 2),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      width: 380,
      backgroundColor: ShopColors.ink,
      actionTextColor: ShopColors.yellow,
      contentTextStyle: TextStyle(fontFamily: 'Poppins', color: Colors.white),
    ),
  );
}

/// The yellow button that moves a purchase forward.
final buyButtonStyle = FilledButton.styleFrom(
  backgroundColor: ShopColors.yellow,
  foregroundColor: ShopColors.ink,
);
