import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../data/models/review.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/format.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/verify_email_notice.dart';

/// Reviews for one restaurant: rating summary, breakdown, written reviews and
/// a "Write a Review" sheet. Uses [ReviewRepository] (see `ApiEndpoints.reviews`).
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key, required this.id});

  final String id;

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  late Future<Restaurant> _restaurant = restaurantRepository.getRestaurant(widget.id);
  ReviewPage? _page;
  bool _loadingReviews = true;
  bool _unavailable = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _loadingReviews = true;
      _error = null;
      _unavailable = false;
    });
    try {
      final page = await reviewRepository.list(widget.id);
      if (!mounted) return;
      setState(() => _page = page);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.statusCode == 404 || e.statusCode == 405) {
          _unavailable = true;
        } else {
          _error = e.message;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load reviews.');
    }
    if (mounted) setState(() => _loadingReviews = false);
  }

  void _reloadAll() {
    setState(() => _restaurant = restaurantRepository.getRestaurant(widget.id));
    _loadReviews();
  }

  Future<void> _write() async {
    if (FirebaseAuth.instance.currentUser == null) {
      Navigator.of(context).pushNamed(AppRoutes.signIn);
      return;
    }
    Review? existing;
    for (final r in _page?.items ?? const <Review>[]) {
      if (r.mine) existing = r;
    }
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _WriteReviewSheet(restaurantId: widget.id, existing: existing),
    );
    if (result != null && mounted) {
      showFoodSnack(context, result == 'deleted' ? 'Review deleted' : 'Thanks for your review!');
      _reloadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Reviews'),
            Expanded(
              child: FutureBuilder<Restaurant>(
                future: _restaurant,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final e = snapshot.error;
                    return ErrorState(
                      message: e is ApiException ? e.message : 'Could not load reviews.',
                      onRetry: _reloadAll,
                    );
                  }
                  return RefreshIndicator(
                    color: FoodColors.brown,
                    onRefresh: () async => _reloadAll(),
                    child: _list(snapshot.data!),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: FoodButton(
                label: 'Write a Review',
                icon: Icons.edit_outlined,
                onPressed: _unavailable ? null : _write,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(Restaurant r) {
    final reviews = _page?.items ?? const <Review>[];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        Text(r.name, style: displayFont(size: 22, weight: FontWeight.w700)),
        const SizedBox(height: 14),
        _Summary(restaurant: r, reviews: reviews),
        const SizedBox(height: 22),
        if (_loadingReviews && _page == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_unavailable)
          const NoticePanel(
            icon: Icons.rate_review_outlined,
            title: 'Reviews unavailable',
            message: 'Reviews are not enabled on the server yet.',
          )
        else if (_error != null)
          ErrorState(message: _error!, onRetry: _loadReviews)
        else if (reviews.isEmpty)
          const EmptyState(
            icon: Icons.rate_review_outlined,
            title: 'No reviews yet',
            message: 'Be the first to share your experience.',
          )
        else
          for (final review in reviews) ...[
            _ReviewTile(review: review),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 16});

  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color: i <= rating ? FoodColors.caramel : FoodColors.beige,
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.restaurant, required this.reviews});

  final Restaurant restaurant;
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final counts = List<int>.filled(6, 0);
    for (final review in reviews) {
      counts[(review.rating.clamp(1, 5) as num).toInt()]++;
    }
    final total = reviews.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  r.rating > 0 ? r.rating.toStringAsFixed(1) : '–',
                  style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, height: 1),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.star_rounded, color: FoodColors.caramel, size: 30),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              r.reviewCount > 0 ? '${groupedCount(r.reviewCount)} reviews' : 'No reviews yet',
              style: TextStyle(color: FoodColors.mute, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: total == 0
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    for (var star = 5; star >= 1; star--)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Text('$star', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(width: 3),
                            Icon(Icons.star_rounded, size: 13, color: FoodColors.caramel),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: counts[star] / total,
                                  minHeight: 7,
                                  backgroundColor: FoodColors.beige.o(0.6),
                                  color: FoodColors.brown,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${(counts[star] * 100 / total).round()}%',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 11.5, color: FoodColors.mute),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final name = review.userName;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: FoodColors.sand,
                child: Text(
                  name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
                  style: displayFont(size: 17, weight: FontWeight.w700, color: FoodColors.brown),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.mine ? '$name (you)' : name,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        StarRow(rating: review.rating, size: 15),
                        const SizedBox(width: 8),
                        Text(
                          timeAgo(review.createdAt),
                          style: TextStyle(color: FoodColors.mute, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review.comment, style: const TextStyle(height: 1.5, fontSize: 14)),
          ],
        ],
      ),
    );
  }
}

class _WriteReviewSheet extends StatefulWidget {
  const _WriteReviewSheet({required this.restaurantId, this.existing});

  final String restaurantId;

  /// Your current review, if you already wrote one (saving edits it).
  final Review? existing;

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  late final _comment = TextEditingController(text: widget.existing?.comment ?? '');
  late int _rating = widget.existing?.rating ?? 0;
  bool _busy = false;
  bool _needsVerify = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      setState(() => _error = 'Tap a star to rate this place.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await reviewRepository.save(
        widget.restaurantId,
        rating: _rating,
        comment: _comment.text.trim(),
      );
      if (mounted) Navigator.of(context).pop('saved');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (e.statusCode == 403) {
          _needsVerify = true;
        } else {
          _error = e.message;
        }
      });
    }
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await reviewRepository.deleteMine(widget.restaurantId);
      if (mounted) Navigator.of(context).pop('deleted');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null ? 'Write a review' : 'Edit your review',
            style: displayFont(size: 22, weight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i star${i == 1 ? '' : 's'}',
                  onPressed: _busy ? null : () => setState(() => _rating = i),
                  icon: Icon(
                    Icons.star_rounded,
                    size: 38,
                    color: i <= _rating ? FoodColors.caramel : FoodColors.beige,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _comment,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: 'Share what you liked (optional)',
              filled: true,
              fillColor: FoodColors.cream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: FoodColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: FoodColors.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: FoodColors.brown, width: 1.6),
              ),
            ),
          ),
          if (_needsVerify) ...[
            const SizedBox(height: 4),
            VerifyEmailNotice(onVerified: () => setState(() => _needsVerify = false)),
          ],
          if (_error != null) ...[
            const SizedBox(height: 4),
            MessageBox(text: _error!, isError: true),
          ],
          const SizedBox(height: 14),
          FoodButton(
            label: widget.existing == null ? 'Post review' : 'Save changes',
            busy: _busy,
            onPressed: _busy ? null : _submit,
          ),
          if (widget.existing != null)
            TextButton(
              onPressed: _busy ? null : _delete,
              child: Text('Delete my review', style: TextStyle(color: FoodColors.danger)),
            ),
        ],
      ),
    );
  }
}
