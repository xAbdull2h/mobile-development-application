# Assignment 2 – Styling, Input and Forms

**Student:** Abdullah Othman Abobakr

This assignment builds on my A1 app (the **Profile** and **Catalog** screens).
I gave the app a light and a dark theme, a custom font, and a new
**Register** tab with a validated registration form.

## How to run

```bash
flutter pub get
flutter run
```

Run the widget tests:

```bash
flutter test
```

## Project structure

```
lib/
  main.dart                       MaterialApp (light + dark theme) and the bottom navigation
  theme/app_theme.dart            ColorScheme.fromSeed, text theme with the custom font, button styles
  widgets/theme_toggle_button.dart  light / dark toggle button in every AppBar
  models/catalog_item.dart        catalog data (from A1)
  models/registration.dart        data of one registration
  screens/profile_screen.dart     A1 profile card, restyled with theme values
  screens/catalog_screen.dart     A1 catalog (list + grid), restyled with theme values
  screens/registration_screen.dart  the registration form (Part 2)
assets/fonts/                     Poppins font files
screenshots/                      screenshots used in this README
test/widget_test.dart             tests for the form and the theme toggle
```

## Part 1 – Theme

- **Light and dark theme:** `lib/theme/app_theme.dart` builds both themes with
  `ColorScheme.fromSeed(seedColor: Colors.brown, brightness: ...)`. Brown is the
  same color as my A1 app. In light mode I kept the A1 beige background and white cards.
- **Follows the system:** in `main.dart` the `MaterialApp` has `theme`, `darkTheme` and
  `themeMode`. The mode starts as `ThemeMode.system`, so the app follows the phone setting.
- **Theme toggle:** every AppBar has an `IconButton` (moon / sun icon) that switches between
  light and dark by hand. The mode is kept in a `ValueNotifier<ThemeMode>`, and a
  `ValueListenableBuilder` rebuilds the `MaterialApp` when it changes.
- **Custom font:** **Poppins** is declared in `pubspec.yaml` (files in `assets/fonts/`) and applied
  **one time** in the theme: `base.textTheme.apply(fontFamily: 'Poppins')`. No `Text` widget sets the font itself.
- **Only theme values in the screens:** the screens take colors from `Theme.of(context).colorScheme`
  (`primary`, `surfaceContainerLow`, `onSurfaceVariant`, `error`, ...) and text styles from
  `Theme.of(context).textTheme`. There is no `Colors.xxx` or `Color(...)` in any screen widget.
  Fixed colors are used only inside `app_theme.dart`.
- **Buttons:** `FilledButton`, `OutlinedButton`, `ElevatedButton` and `TextButton` are styled in
  the theme with `styleFrom` (shape, padding, text style). The screens do not style buttons one by one.

## Part 2 – Registration form

`lib/screens/registration_screen.dart` uses a `Form` with a `GlobalKey<FormState>`.

| Field | Widget | Validation |
|---|---|---|
| Full name | `TextFormField` | required, at least 3 characters |
| Email | `TextFormField`, `keyboardType: TextInputType.emailAddress` | required, checked with a `RegExp` pattern |
| Password | `TextFormField`, `obscureText` | at least 8 characters, eye button to show / hide it |
| Phone number | `TextFormField`, `inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)]` | digits only, 10 digits, starts with 05 |
| Major | `DropdownButtonFormField` | required |
| Experience level | `Slider` with `divisions: 4` and a `label` (inside a `FormField`) | Beginner … Expert |
| Terms | `Checkbox` inside a `FormField<bool>` | must be ticked |

What happens:

- **Submit** calls `_formKey.currentState!.validate()`. Each field shows a clear error message under it.
- After the first failed submit, `autovalidateMode` changes from `disabled` to
  `onUserInteraction`, so the fields check again while the user types.
- If everything is valid, `save()` is called, a `SnackBar` is shown with `ScaffoldMessenger`,
  and an `AlertDialog` shows a summary of the entered values (the password is shown as dots).
- **Reset** calls `_formKey.currentState!.reset()` and clears the whole form, including
  the slider and the checkbox.
- **Gesture (Dismissible):** every successful registration is added to a list under the form.
  **Swipe** a card left or right to delete it. A SnackBar with **Undo** puts it back.
  (Tapping the terms text also ticks the box, with a `GestureDetector`.)
- I used `SingleChildScrollView` + `Column` for the form instead of a `ListView`, because a
  `ListView` only builds the fields that are on screen and `validate()` would skip the others.

## Screenshots

### Light and dark theme

| | Profile | Catalog | Register |
|---|---|---|---|
| **Light** | <img src="screenshots/profile_light.png" width="220"> | <img src="screenshots/catalog_light.png" width="220"> | <img src="screenshots/register_light.png" width="220"> |
| **Dark** | <img src="screenshots/profile_dark.png" width="220"> | <img src="screenshots/catalog_dark.png" width="220"> | <img src="screenshots/register_dark.png" width="220"> |

### Form with validation errors

| Errors after Submit (light) | Bottom of the form (light) | Errors after Submit (dark) |
|---|---|---|
| <img src="screenshots/errors_light_top.png" width="220"> | <img src="screenshots/errors_light_bottom.png" width="220"> | <img src="screenshots/errors_dark_top.png" width="220"> |

### Successful submit

| Valid form | SnackBar + AlertDialog summary |
|---|---|
| <img src="screenshots/filled_light.png" width="220"> | <img src="screenshots/success_dialog.png" width="220"> |

### Gesture: swipe to delete

| Swiping a card | Deleted, with Undo |
|---|---|
| <img src="screenshots/swipe_light.png" width="220"> | <img src="screenshots/swiped_light.png" width="220"> |

## Notes

- Built and tested with Flutter 3.50.3 (`flutter test`: 6 tests pass).
- I import `package:flutter/material.dart` like in class. On Flutter 3.47 and newer,
  `flutter analyze` shows an *info* message that suggests the new `material_ui` package.
  It is only an info, and the app runs normally.
- Poppins font: Google Fonts, SIL Open Font License (`assets/fonts/OFL.txt`).
