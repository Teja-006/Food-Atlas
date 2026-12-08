
import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/food_logo.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/terms_consent.dart';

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
  bool _acceptedTerms = false;

  String? _message;
  bool _messageIsError = true;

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
      if (mounted) {
        setState(() {
          _message = e.message;
          _messageIsError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Something went wrong. Please try again.';
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showConsentError() {
    setState(() {
      _message =
          'Please agree to the Terms & Conditions and Privacy Policy to continue.';
      _messageIsError = true;
    });
  }

  void _submit() {
    if (!_acceptedTerms) {
      _showConsentError();
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    _run(
      () => _auth.signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      ),
    );
  }

  void _google() {
    if (!_acceptedTerms) {
      _showConsentError();
      return;
    }

    _run(() => _auth.signInWithGoogle());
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
                ? [
                    const Color(0xFF1C1715),
                    FoodColors.darkBackground,
                  ]
                : [
                    const Color(0xFFFFF3E0),
                    FoodColors.ivory,
                  ],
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
                    onPressed: _busy
                        ? null
                        : () {
                            Navigator.of(context).pushReplacementNamed(
                              AppRoutes.signIn,
                            );
                          },
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),

                          const Center(
                            child: FoodLogo(
                              size: 44,
                              showPin: false,
                            ),
                          ),

                          const SizedBox(height: 28),

                          Text(
                            'Create Account',
                            textAlign: TextAlign.center,
                            style: displayFont(
                              size: 31,
                              weight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Join the Food Atlas community\nand start exploring.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: context.foodMuted,
                            ),
                          ),

                          const SizedBox(height: 32),

                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                AppTextField(
                                  label: 'Full Name',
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
                                  hint:
                                      'At least 8 characters, with letters and numbers',
                                  icon: Icons.lock_outline,
                                  controller: _password,
                                  isPassword: true,
                                  textInputAction: TextInputAction.done,
                                  validator: Validators.newPassword,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 26),

                          TermsConsent(
                            value: _acceptedTerms,
                            onChanged: (value) {
                              setState(() {
                                _acceptedTerms = value;
                                _message = null;
                              });
                            },
                          ),

                          const SizedBox(height: 22),

                          if (_message != null) ...[
                            MessageBox(
                              text: _message!,
                              isError: _messageIsError,
                            ),
                            const SizedBox(height: 16),
                          ],

                          FoodButton(
                            label: 'Sign Up',
                            icon: Icons.arrow_forward,
                            busy: _busy,
                            onPressed: _busy || !_acceptedTerms
                                ? null
                                : _submit,
                          ),

                          const SizedBox(height: 26),

                          const OrDivider(),

                          const SizedBox(height: 20),

                          SocialButton(
                            label: 'Continue with Google',
                            leading: const GoogleMark(),
                            onPressed: _busy || !_acceptedTerms
                                ? null
                                : _google,
                          ),

                          const SizedBox(height: 28),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Already have an account? '),
                              GestureDetector(
                                onTap: _busy
                                    ? null
                                    : () => Navigator.of(context)
                                        .pushReplacementNamed(
                                          AppRoutes.signIn,
                                        ),
                                child: Text(
                                  'Sign In',
                                  style: TextStyle(
                                    color: context.foodPrimaryLight,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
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
