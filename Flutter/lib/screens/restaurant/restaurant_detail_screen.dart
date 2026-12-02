import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/restaurant_image.dart';
import '../../widgets/state_views.dart';

class RestaurantDetailScreen extends StatefulWidget {
  const RestaurantDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  late Future<Restaurant> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<Restaurant> _fetch() => restaurantRepository.getRestaurant(widget.id);

  void _retry() => setState(() => _future = _fetch());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [_SaveAction(id: widget.id)]),
      body: FutureBuilder<Restaurant>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return ErrorState(
              message: error is ApiException
                  ? error.message
                  : 'Could not load this restaurant.',
              onRetry: _retry,
            );
          }
          return _RestaurantDetails(restaurant: snapshot.data!);
        },
      ),
    );
  }
}

/// Opens a link in a new tab (web) or the matching app (phone).
Future<void> _launch(BuildContext context, Uri? uri) async {
  final messenger = ScaffoldMessenger.of(context);
  const allowed = {'http', 'https', 'tel', 'mailto'};
  if (uri == null || !allowed.contains(uri.scheme)) {
    messenger.showSnackBar(const SnackBar(content: Text('This link is not available.')));
    return;
  }
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open the link.')));
    }
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text('Could not open the link.')));
  }
}

Uri _directionsUri(Restaurant r) {
  final hasCoordinates = r.lat != 0 || r.lng != 0;
  final destination = hasCoordinates
      ? '${r.lat},${r.lng}'
      : Uri.encodeComponent('${r.name} ${r.address}');
  return Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$destination');
}

class _RestaurantDetails extends StatelessWidget {
  const _RestaurantDetails({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final morePhotos = r.images.length > 1 ? r.images.sublist(1) : const <String>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: RestaurantImage(url: r.heroImage),
          ),
        ),
        const SizedBox(height: 20),
        Text(r.name, style: displayFont(size: 30, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          children: [
            if (r.rating > 0) ...[
              const Icon(Icons.star_rounded, size: 18, color: FoodColors.caramel),
              const SizedBox(width: 4),
              Text(r.rating.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(width: 8),
            ],
            Text(
              r.reviewCount > 0 ? '${r.reviewCount} reviews' : 'No reviews yet',
              style: const TextStyle(color: FoodColors.mute, fontSize: 14),
            ),
          ],
        ),
        if (r.cuisine.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(r.cuisine, style: const TextStyle(color: FoodColors.mute, fontSize: 15)),
        ],
        if (r.description.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(r.description, style: const TextStyle(height: 1.6, fontSize: 15)),
        ],
        const SizedBox(height: 22),
        _DetailsCard(restaurant: r),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: () => _launch(context, _directionsUri(r)),
          icon: const Icon(Icons.directions_outlined),
          label: const Text('Get Directions'),
        ),
        if (r.zomatoUrl != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _launch(context, Uri.tryParse(r.zomatoUrl!)),
            child: const Text('Order on Zomato'),
          ),
        ],
        if (r.swiggyUrl != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _launch(context, Uri.tryParse(r.swiggyUrl!)),
            child: const Text('Order on Swiggy'),
          ),
        ],
        if (r.menuImage != null) ...[
          const SizedBox(height: 28),
          _SectionTitle('Menu'),
          const SizedBox(height: 12),
          Container(
            height: 380,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: FoodColors.line),
            ),
            child: RestaurantImage(url: r.menuImage, fit: BoxFit.contain),
          ),
        ],
        if (morePhotos.isNotEmpty) ...[
          const SizedBox(height: 28),
          _SectionTitle('Photos'),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: morePhotos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 220,
                  child: RestaurantImage(url: morePhotos[i]),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
        _SectionTitle('Reviews'),
        const SizedBox(height: 8),
        const Text(
          'Reviews are coming soon.',
          style: TextStyle(color: FoodColors.mute, fontSize: 14),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: displayFont(size: 22, weight: FontWeight.w700));
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final rows = <Widget>[
      if (r.address.isNotEmpty)
        _InfoRow(icon: Icons.place_outlined, label: 'Address', value: r.address),
      if (r.hours.isNotEmpty)
        _InfoRow(icon: Icons.schedule_outlined, label: 'Hours', value: r.hours),
      if (r.phone.isNotEmpty)
        _InfoRow(
          icon: Icons.call_outlined,
          label: 'Phone',
          value: r.phone,
          onTap: () => _launch(context, Uri(scheme: 'tel', path: r.phone)),
        ),
      if (r.businessEmail != null)
        _InfoRow(
          icon: Icons.mail_outline,
          label: 'Email',
          value: r.businessEmail!,
          onTap: () => _launch(context, Uri(scheme: 'mailto', path: r.businessEmail)),
        ),
    ];

    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoodColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 24, color: FoodColors.line),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: FoodColors.brown),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(color: FoodColors.mute, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: onTap == null ? FoodColors.espresso : FoodColors.brown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


/// Bookmark button in the app bar. Saves to the signed-in user's account.
class _SaveAction extends StatefulWidget {
  const _SaveAction({required this.id});

  final String id;

  @override
  State<_SaveAction> createState() => _SaveActionState();
}

class _SaveActionState extends State<_SaveAction> {
  bool? _saved; // null while the first check is running
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (FirebaseAuth.instance.currentUser == null) {
      if (mounted) setState(() => _saved = false);
      return;
    }
    try {
      final places = await restaurantRepository.savedPlaces();
      if (mounted) setState(() => _saved = places.any((r) => r.id == widget.id));
    } catch (_) {
      if (mounted) setState(() => _saved = false);
    }
  }

  Future<void> _toggle() async {
    if (FirebaseAuth.instance.currentUser == null) {
      Navigator.of(context).pushNamed(AppRoutes.signIn);
      return;
    }
    final current = _saved ?? false;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _saved = !current;
    });
    try {
      await restaurantRepository.setSaved(widget.id, saved: !current);
    } catch (_) {
      if (mounted) setState(() => _saved = current);
      messenger.showSnackBar(const SnackBar(content: Text('Could not update saved places.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = _saved ?? false;
    return IconButton(
      tooltip: saved ? 'Remove from saved' : 'Save place',
      onPressed: _busy || _saved == null ? null : _toggle,
      icon: Icon(
        saved ? Icons.bookmark : Icons.bookmark_border,
        color: FoodColors.brown,
      ),
    );
  }
}
