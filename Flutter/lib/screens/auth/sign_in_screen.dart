import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/food_logo.dart';
import '../../widgets/form_parts.dart';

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

  void _back() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.foodBackground,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.foodIsDark
                ? [const Color(0xFF1C1715), FoodColors.darkBackground]
                : [const Color(0xFFFFF3E0), FoodColors.ivory],
            stops: const [0, 0.45],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 0, 0),
                  child: IconButton(
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _busy ? null : _back,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: FoodLogo(size: 44, showPin: false)),
                          const SizedBox(height: 28),
                          Text(
                            'Welcome Back',
                            textAlign: TextAlign.center,
                            style: displayFont(size: 31, weight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Login to continue your\nfood journey.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.45,
                              color: context.foodMuted,
                            ),
                          ),
                          const SizedBox(height: 26),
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
                                const SizedBox(height: 14),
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
                              child: Text(
                                'Forgot password?',
                                style: TextStyle(
                                  color: context.foodPrimaryLight,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          if (_message != null) ...[
                            MessageBox(text: _message!, isError: _messageIsError),
                            const SizedBox(height: 12),
                          ],
                          FoodButton(
                            label: 'Sign In',
                            icon: Icons.arrow_forward,
                            busy: _busy,
                            onPressed: _busy ? null : _submit,
                          ),
                          const SizedBox(height: 22),
                          const OrDivider(),
                          const SizedBox(height: 16),
                          SocialButton(
                            label: 'Continue with Google',
                            leading: const GoogleMark(),
                            onPressed: _busy ? null : _google,
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Don't have an account? "),
                              GestureDetector(
                                onTap: _busy
                                    ? null
                                    : () => Navigator.of(context)
                                        .pushReplacementNamed(AppRoutes.signUp),
                                child: Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: context.foodPrimaryLight,
                                    fontWeight: FontWeight.w800,
                                  ),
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
            ],
          ),
        ),
      ),
    );
  }
}
