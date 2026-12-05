import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/submission.dart';
import '../../widgets/format.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/sign_in_required.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/verify_email_notice.dart';

/// "My Contributions": places you submitted, their review status, and withdraw.
class MySubmissionsScreen extends StatelessWidget {
  const MySubmissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'My Contributions'),
            Expanded(
              child: StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.data == null) {
                    return const SignInRequired(
                      icon: Icons.add_business_outlined,
                      title: 'Your contributions',
                      message: 'Sign in to see the places you have added.',
                    );
                  }
                  return const _List();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatefulWidget {
  const _List();

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  List<Submission> _items = const [];
  bool _loading = true;
  bool _needsVerify = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _needsVerify = false;
    });
    try {
      final items = await submissionRepository.mine();
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.statusCode == 403) {
          _needsVerify = true;
        } else {
          _error = e.message;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load your contributions.');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _withdraw(Submission s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw this place?'),
        content: Text('"${s.name}" will no longer be reviewed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Keep it', style: TextStyle(color: FoodColors.mute)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Withdraw', style: TextStyle(color: FoodColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await submissionRepository.withdraw(s.id);
      if (mounted) showFoodSnack(context, 'Submission withdrawn');
      _load();
    } on ApiException catch (e) {
      if (mounted) showFoodSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_needsVerify) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: VerifyEmailNotice(onVerified: _load),
      );
    }
    if (_error != null && _items.isEmpty) return ErrorState(message: _error!, onRetry: _load);
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.add_business_outlined,
        title: 'No contributions yet',
        message: 'Add a restaurant with the + button and track its review here.',
      );
    }
    return RefreshIndicator(
      color: FoodColors.brown,
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _Tile(
          submission: _items[i],
          onWithdraw: () => _withdraw(_items[i]),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.submission, required this.onWithdraw});

  final Submission submission;
  final VoidCallback onWithdraw;

  (String, Color) get _badge {
    switch (submission.status) {
      case 'approved':
        return ('Approved', FoodColors.success);
      case 'rejected':
        return ('Not approved', FoodColors.danger);
      case 'withdrawn':
        return ('Withdrawn', FoodColors.mute);
      default:
        return ('In review', FoodColors.caramel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = submission;
    final (label, color) = _badge;
    return SoftCard(
      padding: const EdgeInsets.all(16),
      onTap: s.isApproved && s.restaurantId != null
          ? () => Navigator.of(context).pushNamed(AppRoutes.restaurantPath(s.restaurantId!))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.o(0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            joinDistinct([s.cuisine, s.address]),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: FoodColors.mute, fontSize: 13),
          ),
          if (s.submittedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Submitted ${timeAgo(s.submittedAt)}',
              style: TextStyle(color: FoodColors.mute, fontSize: 12),
            ),
          ],
          if (s.reason != null && s.reason!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Reason: ${s.reason}', style: const TextStyle(fontSize: 13, height: 1.4)),
          ],
          if (s.isPending) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onWithdraw,
                child: Text('Withdraw', style: TextStyle(color: FoodColors.danger)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
