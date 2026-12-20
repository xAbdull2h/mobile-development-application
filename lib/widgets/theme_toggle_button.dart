import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Icon button in the AppBar of every screen.
// It switches the app between the light and the dark theme by hand.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Check which theme is showing now.
    // This also works while the mode is still ThemeMode.system.
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: () {
        themeModeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
      },
    );
  }
}
