import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/food_logo.dart';
import 'sign_in_screen.dart' show MessageBox, OrDivider, Spinner;
import '../../core/app_services.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final AuthService _auth = authService;

  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } on AuthException catch (e) {
      if (mounted) setState(() => _message = e.message);
    } catch (_) {
      if (mounted) setState(() => _message = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _run(() => _auth.signUp(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: FoodLogo(size: 44)),
                  const SizedBox(height: 24),
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: displayFont(size: 30, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Join the Food Atlas community and start exploring.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: FoodColors.mute, fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AppTextField(
                          label: 'Full name',
                          icon: Icons.person_outline,
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          validator: Validators.name,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Email',
                          icon: Icons.mail_outline,
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Password',
                          hint: 'At least 8 characters, letters and numbers',
                          icon: Icons.lock_outline,
                          controller: _password,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: Validators.newPassword,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_message != null) ...[
                    MessageBox(text: _message!, isError: true),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy ? const Spinner() : const Text('Sign Up  →'),
                  ),
                  const SizedBox(height: 24),
                  const OrDivider(),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _run(() => _auth.signInWithGoogle()),
                    icon: const Icon(Icons.g_mobiledata, size: 30, color: FoodColors.brown),
                    label: const Text('Continue with Google'),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Already have an account? ', style: TextStyle(color: FoodColors.mute)),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).pushReplacementNamed(AppRoutes.signIn),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(color: FoodColors.brown, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
