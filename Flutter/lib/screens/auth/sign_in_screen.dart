import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/food_logo.dart';
import '../../core/app_services.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final AuthService _auth = authService;

  bool _busy = false;
  String? _message;
  bool _messageIsError = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showError(String text) {
    setState(() {
      _message = text;
      _messageIsError = true;
    });
  }

  void _showInfo(String text) {
    setState(() {
      _message = text;
      _messageIsError = false;
    });
  }

  Future<void> _run(Future<void> Function() action, {VoidCallback? onSuccess}) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      if (!mounted) return;
      onSuccess?.call();
    } on AuthException catch (e) {
      if (mounted) _showError(e.message);
    } catch (_) {
      if (mounted) _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _run(
      () => _auth.signIn(email: _email.text.trim(), password: _password.text),
      onSuccess: () => Navigator.of(context).pushReplacementNamed(AppRoutes.home),
    );
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (Validators.email(email) != null) {
      _showError('Enter your email above first.');
      return;
    }
    await _run(() => _auth.sendPasswordReset(email));
    if (mounted && _message == null) {
      _showInfo('If an account exists for this email, a reset link is on its way.');
    }
  }

  void _google() {
    _run(
      () => _auth.signInWithGoogle(),
      onSuccess: () => Navigator.of(context).pushReplacementNamed(AppRoutes.home),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Center(child: FoodLogo(size: 44)),
                  const SizedBox(height: 28),
                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: displayFont(size: 30, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Login to continue your food journey.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: FoodColors.mute, fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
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
                          icon: Icons.lock_outline,
                          controller: _password,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: Validators.password,
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _busy ? null : _forgotPassword,
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(color: FoodColors.brown, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  if (_message != null) ...[
                    MessageBox(text: _message!, isError: _messageIsError),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy ? const Spinner() : const Text('Sign In  →'),
                  ),
                  const SizedBox(height: 24),
                  const OrDivider(),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _google,
                    icon: const Icon(Icons.g_mobiledata, size: 30, color: FoodColors.brown),
                    label: const Text('Continue with Google'),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account? ", style: TextStyle(color: FoodColors.mute)),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).pushReplacementNamed(AppRoutes.signUp),
                        child: const Text(
                          'Sign Up',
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

/// Shared between sign-in and sign-up.
class MessageBox extends StatelessWidget {
  const MessageBox({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? FoodColors.danger : FoodColors.success;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 14)),
      ),
    );
  }
}

class Spinner extends StatelessWidget {
  const Spinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: FoodColors.line)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text('or continue with', style: TextStyle(color: FoodColors.mute, fontSize: 13)),
        ),
        Expanded(child: Divider(color: FoodColors.line)),
      ],
    );
  }
}
