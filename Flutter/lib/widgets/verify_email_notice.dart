import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'notice_panel.dart';
import 'soft_card.dart';

/// Shown when an action needs a verified email (adding places, writing reviews).
/// Lets the user resend the email and re-check once they have clicked the link.
class VerifyEmailNotice extends StatefulWidget {
  const VerifyEmailNotice({super.key, required this.onVerified, this.message});

  final VoidCallback onVerified;
  final String? message;

  @override
  State<VerifyEmailNotice> createState() => _VerifyEmailNoticeState();
}

class _VerifyEmailNoticeState extends State<VerifyEmailNotice> {
  bool _busy = false;

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      if (mounted) showFoodSnack(context, 'Verification email sent. Check your inbox.');
    } on FirebaseAuthException catch (e) {
      if (mounted) showFoodSnack(context, e.message ?? 'Could not send the email.');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    final user = FirebaseAuth.instance.currentUser;
    await user?.reload();
    await user?.getIdToken(true); // refresh so the server sees the verified email
    if (!mounted) return;
    setState(() => _busy = false);
    if (FirebaseAuth.instance.currentUser?.emailVerified ?? false) {
      widget.onVerified();
    } else {
      showFoodSnack(context, 'Not verified yet. Open the link in the email first.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? 'your email';
    return SoftCard(
      color: FoodColors.caramel.o(0.12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.mark_email_unread_outlined, color: FoodColors.brown),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Verify your email first',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.message ??
                'To keep Food Atlas spam-free, we need a verified email. We sent a link to $email.',
            style: TextStyle(color: FoodColors.mute, height: 1.45, fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _resend,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                  child: const Text('Resend email'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : _check,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                  child: const Text("I've verified"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
