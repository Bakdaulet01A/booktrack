import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/env.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_view.dart';
import 'auth_model.dart';

/// Sign in with DummyJSON (fake in the skeleton).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final ok = await context.read<AuthModel>().login(
      _username.text,
      _password.text,
    );
    if (!mounted || !ok) return;
    await Navigator.pushReplacementNamed(context, Routes.explore);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final error = auth.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _LoginHeader(),
                    const SizedBox(height: 32),
                    _UsernameField(controller: _username),
                    const SizedBox(height: 16),
                    _PasswordField(controller: _password, onSubmit: _submit),
                    const SizedBox(height: 16),
                    if (error != null)
                      Text(
                        ErrorView.messageFor(error),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 16),
                    BusyButton(
                      label: 'Sign in',
                      busy: auth.isBusy,
                      onPressed: _submit,
                    ),
                    if (Env.useFakes) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Demo account: emilys / emilyspass',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(
          Icons.menu_book_rounded,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text('BookTrack', style: text.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Find books, keep your library and track your reading.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _UsernameField extends StatelessWidget {
  const _UsernameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Username'),
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username],
      validator: (value) =>
          (value ?? '').trim().isEmpty ? 'Enter your username' : null,
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: (_) => onSubmit(),
      validator: (value) =>
          (value ?? '').isEmpty ? 'Enter your password' : null,
    );
  }
}
