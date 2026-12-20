import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/registration.dart';
import '../widgets/theme_toggle_button.dart';

// Screen 3 (new in A2): Registration form
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  // The key gives access to the FormState (validate, save and reset)
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Off at the start, so the user does not see errors before typing.
  // After the first failed submit it becomes onUserInteraction, so the
  // fields are checked again while the user types.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  // true = password shows as dots
  bool _hidePassword = true;

  // The values are copied here by onSaved when save() is called
  String _name = '';
  String _email = '';
  String _password = '';
  String _phone = '';
  String _major = '';
  double _experience = 0;

  // People who registered successfully (shown under the form)
  final List<Registration> _registrations = [];
  int _nextId = 1;

  static const List<String> majors = [
    'Computer Science',
    'Information Systems',
    'Software Engineering',
    'Cybersecurity',
    'Artificial Intelligence',
  ];

  // One name for each position of the slider (0 to 4)
  static const List<String> experienceLevels = [
    'Beginner',
    'Basic',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // Pattern for an email like name@example.com
  static final RegExp emailPattern = RegExp(
    r'^[\w.+-]+@([\w-]+\.)+[a-zA-Z]{2,}$',
  );

  // ---------------- Validators ----------------

  String? _validateName(String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Please enter your full name';
    }
    if (name.length < 3) {
      return 'Name must be at least 3 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Please enter your email';
    }
    if (!emailPattern.hasMatch(email)) {
      return 'Enter a valid email, like name@example.com';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final String phone = value ?? '';
    if (phone.isEmpty) {
      return 'Please enter your phone number';
    }
    if (phone.length != 10 || !phone.startsWith('05')) {
      return 'Phone must be 10 digits and start with 05';
    }
    return null;
  }

  // ---------------- Buttons ----------------

  void _submit() {
    // validate() runs the validator of every field and shows the errors
    if (!_formKey.currentState!.validate()) {
      // First failed submit: from now on check the fields while typing
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    // Everything is valid: save() calls onSaved of every field
    _formKey.currentState!.save();

    final Registration registration = Registration(
      id: _nextId++,
      name: _name,
      email: _email,
      phone: _phone,
      major: _major,
      experience: experienceLevels[_experience.round()],
    );

    setState(() {
      _registrations.insert(0, registration);
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Welcome $_name! You are registered.')),
      );

    _showSummaryDialog(registration);
  }

  void _reset() {
    // Puts every field back to its first value and removes the errors
    _formKey.currentState!.reset();
    setState(() {
      _autovalidateMode = AutovalidateMode.disabled;
      _hidePassword = true;
    });
  }

  void _showSummaryDialog(Registration registration) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          icon: const Icon(Icons.check_circle_outline, size: 40),
          title: const Text('Registration complete'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SummaryRow(label: 'Name', value: registration.name),
              SummaryRow(label: 'Email', value: registration.email),
              // never show the real password, only one dot per character
              SummaryRow(label: 'Password', value: '•' * _password.length),
              SummaryRow(label: 'Phone', value: registration.phone),
              SummaryRow(label: 'Major', value: registration.major),
              SummaryRow(label: 'Experience', value: registration.experience),
              const SummaryRow(label: 'Terms', value: 'Accepted'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Gesture: called when a registration card is swiped away
  void _removeRegistration(Registration registration) {
    final int index = _registrations.indexOf(registration);
    setState(() {
      _registrations.removeAt(index);
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${registration.name} was removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                _registrations.insert(index, registration);
              });
            },
          ),
        ),
      );
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    const SizedBox gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
        actions: const [ThemeToggleButton()],
      ),
      body: SafeArea(
        // SingleChildScrollView + Column (not a ListView) so all the fields
        // are always built. A ListView only builds the fields on screen,
        // and validate() would skip the ones that are not built.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidateMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Create your account',
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fill in all the fields, then press Submit.',
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),

                // Full name: required, at least 3 characters
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    hintText: 'e.g. Abdullah Othman',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: _validateName,
                  onSaved: (value) => _name = value!.trim(),
                ),
                gap,

                // Email: email keyboard, checked with a pattern
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'name@example.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                  onSaved: (value) => _email = value!.trim(),
                ),
                gap,

                // Password: hidden, at least 8 characters, show / hide button
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    helperText: 'At least 8 characters',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _hidePassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        _hidePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _hidePassword = !_hidePassword;
                        });
                      },
                    ),
                  ),
                  obscureText: _hidePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.next,
                  validator: _validatePassword,
                  onSaved: (value) => _password = value!,
                ),
                gap,

                // Phone: digits only (inputFormatters), max 10 digits
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: '05XXXXXXXX',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: _validatePhone,
                  onSaved: (value) => _phone = value!,
                ),
                gap,

                // Major: dropdown, required
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Major',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: majors.map((major) {
                    return DropdownMenuItem<String>(
                      value: major,
                      child: Text(major),
                    );
                  }).toList(),
                  // the form field keeps the chosen value by itself
                  onChanged: (value) {},
                  validator: (value) {
                    if (value == null) {
                      return 'Please choose your major';
                    }
                    return null;
                  },
                  onSaved: (value) => _major = value!,
                ),
                gap,

                // Experience level: Slider with divisions and a label.
                // It is inside a FormField so reset() also resets it.
                FormField<double>(
                  initialValue: 0,
                  onSaved: (value) => _experience = value ?? 0,
                  builder: (field) {
                    final double value = field.value ?? 0;
                    final String level = experienceLevels[value.round()];
                    return InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Experience level: $level',
                        prefixIcon: const Icon(Icons.trending_up),
                        contentPadding: const EdgeInsets.fromLTRB(0, 12, 12, 4),
                      ),
                      child: Slider(
                        value: value,
                        min: 0,
                        max: 4,
                        divisions: 4, // 5 levels
                        label: level, // shown on the thumb when dragging
                        onChanged: field.didChange,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // Terms: a Checkbox inside a FormField, must be ticked
                FormField<bool>(
                  initialValue: false,
                  validator: (value) {
                    if (value != true) {
                      return 'You must accept the terms to continue';
                    }
                    return null;
                  },
                  builder: (field) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: field.value,
                              isError: field.hasError,
                              onChanged: field.didChange,
                            ),
                            Expanded(
                              // tapping the text also ticks the box
                              child: GestureDetector(
                                onTap: () {
                                  field.didChange(!(field.value ?? false));
                                },
                                child: Text(
                                  'I accept the terms and conditions',
                                  style: text.bodyLarge,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (field.hasError)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(
                              field.errorText!,
                              style: text.bodySmall?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Buttons (styled in the theme with styleFrom)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check),
                        label: const Text('Submit'),
                      ),
                    ),
                  ],
                ),

                // List of the people who registered
                if (_registrations.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    'Registered (${_registrations.length})',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Swipe a card left or right to delete it',
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final Registration registration in _registrations)
                    _buildRegistrationCard(registration),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Gesture: Dismissible lets the user swipe a card away to delete it
  Widget _buildRegistrationCard(Registration registration) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey<int>(registration.id),
      background: _deleteBackground(Alignment.centerLeft),
      secondaryBackground: _deleteBackground(Alignment.centerRight),
      onDismissed: (direction) => _removeRegistration(registration),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: colors.secondaryContainer,
            foregroundColor: colors.onSecondaryContainer,
            child: Text(registration.name[0].toUpperCase()),
          ),
          title: Text(registration.name),
          subtitle: Text('${registration.major} · ${registration.experience}'),
          trailing: Icon(Icons.swipe, color: colors.onSurfaceVariant),
        ),
      ),
    );
  }

  // Red area that shows behind a card while it is being swiped
  Widget _deleteBackground(Alignment alignment) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: alignment,
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
    );
  }
}

// One line in the summary dialog, for example "Email: name@example.com"
class SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const SummaryRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value, style: text.bodyMedium)),
        ],
      ),
    );
  }
}
