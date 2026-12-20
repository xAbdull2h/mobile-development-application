import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:assignment2/main.dart';
import 'package:assignment2/screens/registration_screen.dart';
import 'package:assignment2/theme/app_theme.dart';

// The registration screen alone, inside a MaterialApp with my light theme
Widget buildForm() {
  return MaterialApp(theme: AppTheme.light, home: const RegistrationScreen());
}

// Finds a text field by its label
Finder field(String label) => find.widgetWithText(TextFormField, label);

// Fills every field with correct values
Future<void> fillValidForm(WidgetTester tester) async {
  await tester.enterText(field('Full name'), 'Abdullah Othman');
  await tester.enterText(field('Email'), 'abdullah@example.com');
  await tester.enterText(field('Password'), 'secret123');
  await tester.ensureVisible(field('Phone number'));
  await tester.enterText(field('Phone number'), '0512345678');

  await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Computer Science').last);
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.byType(Checkbox));
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
}

Future<void> pressButton(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Submitting an empty form shows an error under each field', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm());

    await pressButton(tester, 'Submit');

    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Please choose your major'), findsOneWidget);
    expect(find.text('You must accept the terms to continue'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('After a failed submit the fields re-validate while typing', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm());

    // before the first submit, no errors while typing
    await tester.enterText(field('Full name'), 'Ab');
    await tester.pump();
    expect(find.text('Name must be at least 3 characters'), findsNothing);

    await pressButton(tester, 'Submit');
    expect(find.text('Name must be at least 3 characters'), findsOneWidget);

    // now the error goes away as soon as the name is long enough
    await tester.enterText(field('Full name'), 'Abdullah');
    await tester.pump();
    expect(find.text('Name must be at least 3 characters'), findsNothing);

    await tester.enterText(field('Email'), 'abdullah@mail');
    await tester.pump();
    expect(
      find.text('Enter a valid email, like name@example.com'),
      findsOneWidget,
    );
  });

  testWidgets('Phone field accepts digits only (max 10)', (tester) async {
    await tester.pumpWidget(buildForm());

    await tester.enterText(field('Phone number'), '05ab12-34x5678999');
    await tester.pump();

    final TextField phone = tester.widget<TextField>(
      find.descendant(
        of: field('Phone number'),
        matching: find.byType(TextField),
      ),
    );
    expect(phone.controller!.text, '0512345678');
  });

  testWidgets('Password show / hide button', (tester) async {
    await tester.pumpWidget(buildForm());

    TextField password() => tester.widget<TextField>(
      find.descendant(of: field('Password'), matching: find.byType(TextField)),
    );

    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(password().obscureText, isFalse);
  });

  testWidgets('Valid form: SnackBar, summary dialog, swipe and reset', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm());
    await fillValidForm(tester);

    await pressButton(tester, 'Submit');

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Registration complete'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Computer Science'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Registered (1)'), findsOneWidget);

    // Reset clears the form
    await pressButton(tester, 'Reset');
    expect(find.text('abdullah@example.com'), findsNothing);

    // wait until the SnackBar is gone (it shows for 4 seconds)
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Swipe the card away (Dismissible). The first registration has id 1.
    // (find by key, because the SnackBar is also inside a Dismissible)
    final Finder card = find.byKey(const ValueKey<int>(1));
    await tester.ensureVisible(card);
    await tester.drag(card, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.text('Registered (1)'), findsNothing);
    expect(find.text('Abdullah Othman was removed'), findsOneWidget);
  });

  testWidgets('Theme follows the system and the toggle switches it', (
    tester,
  ) async {
    themeModeNotifier.value = ThemeMode.system;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const MyApp());

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);

    Brightness currentBrightness() => Theme.of(
      tester.element(find.text('Abdullah Othman Abobakr')),
    ).brightness;

    expect(currentBrightness(), Brightness.light);

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();
    expect(currentBrightness(), Brightness.dark);

    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pumpAndSettle();
    expect(currentBrightness(), Brightness.light);

    themeModeNotifier.value = ThemeMode.system;
  });
}
