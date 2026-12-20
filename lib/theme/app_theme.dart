import 'package:flutter/material.dart';

// Holds the theme mode of the whole app.
// It starts as ThemeMode.system, so the app follows the phone setting.
// The ThemeToggleButton changes it to light or dark by hand.
final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

// All the colors and fonts of the app are defined here.
// The screens never use fixed colors. They only read
// Theme.of(context).colorScheme and Theme.of(context).textTheme.
class AppTheme {
  // Fixed colors are fine here because this is the theme definition.
  static const Color seedColor = Colors.brown; // same brown as A1
  static const Color beige = Color(0xFFF5EFE6); // A1 background color
  static const Color white = Colors.white; // A1 card color

  // The custom font, declared in pubspec.yaml
  static const String fontFamily = 'Poppins';

  static final ThemeData light = _buildTheme(Brightness.light);
  static final ThemeData dark = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    // Keep the A1 look in light mode: beige background and white cards.
    if (brightness == Brightness.light) {
      colorScheme = colorScheme.copyWith(
        surface: beige,
        surfaceContainerLow: white,
      );
    }

    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
    );

    // The custom font is applied one time here, through the text theme,
    // so I don't have to repeat it on every Text widget.
    final TextTheme textTheme = base.textTheme.apply(fontFamily: fontFamily);

    // One shape for buttons and text fields
    final RoundedRectangleBorder roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const EdgeInsets buttonPadding = EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 14,
    );
    final TextStyle? buttonText = textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      textTheme: textTheme,

      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),

      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // The buttons are styled here with styleFrom, so every button in the
      // app gets the same shape and padding.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: buttonPadding,
          shape: roundedShape,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: buttonPadding,
          shape: roundedShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: buttonPadding,
          shape: roundedShape,
          textStyle: buttonText,
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: roundedShape, textStyle: buttonText),
      ),

      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
