import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/format.dart';
import '../../widgets/map_pin.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/restaurant_image.dart';
import '../../widgets/save_button.dart';
import '../../widgets/soft_card.dart';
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
      body: FutureBuilder<Restaurant>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Stack(
              children: [
                Center(child: CircularProgressIndicator()),
                SafeArea(child: _BackButton()),
              ],
            );
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Stack(
              children: [
                ErrorState(
                  message: error is ApiException
                      ? error.message
                      : 'Could not load this restaurant.',
                  onRetry: _retry,
                ),
                const SafeArea(child: _BackButton()),
              ],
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

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: _RoundButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onTap: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// Translucent round button used over the hero photo.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap, this.color});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: FoodColors.cream.o(0.92),
          ),
          child: Icon(icon, size: 20, color: color ?? FoodColors.espresso),
        ),
      ),
    );
  }
}

enum _Tab { overview, menu, reviews, photos }

class _RestaurantDetails extends StatefulWidget {
  const _RestaurantDetails({required this.restaurant});

  final Restaurant restaurant;

  @override
  State<_RestaurantDetails> createState() => _RestaurantDetailsState();
}

class _RestaurantDetailsState extends State<_RestaurantDetails> {
  final _pager = PageController();
  int _photo = 0;
  _Tab _tab = _Tab.overview;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final r = widget.restaurant;
    final text = joinDistinct([r.name, r.address], separator: ' — ') +
        (kIsWeb ? '\n${Uri.base}' : '');
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showFoodSnack(context, 'Link copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    final top = MediaQuery.of(context).padding.top;
    final images = r.images;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 320 + top,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (images.isEmpty)
                const RestaurantImage()
              else
                PageView.builder(
                  controller: _pager,
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _photo = i),
                  itemBuilder: (context, i) => RestaurantImage(url: images[i]),
                ),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.center,
                      colors: [FoodColors.espresso.o(0.45), Colors.transparent],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: top + 10,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    _RoundButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    ListenableBuilder(
                      listenable: savedPlacesStore,
                      builder: (context, _) {
                        final saved = savedPlacesStore.contains(r.id);
                        return _RoundButton(
                          icon: saved ? Icons.favorite : Icons.favorite_border,
                          tooltip: saved ? 'Remove from saved' : 'Save place',
                          color: saved ? FoodColors.danger : FoodColors.espresso,
                          onTap: () => toggleSaved(context, r),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    _RoundButton(icon: Icons.ios_share, tooltip: 'Share', onTap: _share),
                  ],
                ),
              ),
              // Rounded top edge of the sheet that overlaps the photo.
              Positioned(
                left: 0,
                right: 0,
                bottom: -1,
                child: Container(
                  height: 30,
                  decoration: const BoxDecoration(
                    color: FoodColors.ivory,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                ),
              ),
              if (images.length > 1)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 38,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < images.length && i < 8; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _photo ? 16 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _photo ? Colors.white : Colors.white.o(0.55),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.name, style: displayFont(size: 29, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              _RatingRow(restaurant: r),
              if (joinDistinct([r.cuisine, r.category]).isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  joinDistinct([r.cuisine, r.category]),
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
              if (r.address.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(Icons.location_on_outlined, size: 17, color: FoodColors.brown),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(r.address, style: const TextStyle(fontSize: 13.5, height: 1.35)),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _ActionRow(
                restaurant: r,
                onDirections: () => _launch(context, _directionsUri(r)),
                onShare: _share,
              ),
              const SizedBox(height: 18),
              _TabBar(
                selected: _tab,
                onSelect: (t) => setState(() => _tab = t),
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_tab),
                  child: _tabContent(r),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tabContent(Restaurant r) {
    switch (_tab) {
      case _Tab.overview:
        return _Overview(restaurant: r);
      case _Tab.menu:
        return _MenuTab(restaurant: r);
      case _Tab.reviews:
        return _ReviewsTab(restaurant: r);
      case _Tab.photos:
        return _PhotosTab(restaurant: r);
    }
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return Row(
      children: [
        if (r.rating > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: FoodColors.caramel.o(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, size: 16, color: FoodColors.caramel),
                const SizedBox(width: 3),
                Text(
                  r.rating.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          r.reviewCount > 0 ? '(${compactCount(r.reviewCount)} reviews)' : 'No reviews yet',
          style: const TextStyle(color: FoodColors.mute, fontSize: 13),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.restaurant,
    required this.onDirections,
    required this.onShare,
  });

  final Restaurant restaurant;
  final VoidCallback onDirections;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: _PillAction(
            icon: Icons.near_me_outlined,
            label: 'Directions',
            filled: true,
            onTap: onDirections,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: ListenableBuilder(
            listenable: savedPlacesStore,
            builder: (context, _) {
              final saved = savedPlacesStore.contains(restaurant.id);
              return _PillAction(
                icon: saved ? Icons.bookmark : Icons.bookmark_border,
                label: saved ? 'Saved' : 'Save',
                onTap: () => toggleSaved(context, restaurant),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: _PillAction(icon: Icons.share_outlined, label: 'Share', onTap: onShare),
        ),
      ],
    );
  }
}

class _PillAction extends StatelessWidget {
  const _PillAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : FoodColors.espresso;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: filled ? null : FoodColors.cream,
          gradient: filled
              ? const LinearGradient(colors: [FoodColors.brownLight, FoodColors.brown])
              : null,
          border: filled ? null : Border.all(color: FoodColors.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.selected, required this.onSelect});

  final _Tab selected;
  final ValueChanged<_Tab> onSelect;

  static const _labels = {
    _Tab.overview: 'Overview',
    _Tab.menu: 'Menu',
    _Tab.reviews: 'Reviews',
    _Tab.photos: 'Photos',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: FoodColors.line)),
      ),
      child: Row(
        children: [
          for (final t in _Tab.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == t ? FoodColors.sand : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _labels[t]!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected == t ? FontWeight.w800 : FontWeight.w600,
                      color: selected == t ? FoodColors.espresso : FoodColors.mute,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final hasMap = r.lat != 0 || r.lng != 0;

    final infoRows = <Widget>[
      if (r.hours.isNotEmpty)
        _InfoRow(icon: Icons.schedule_outlined, value: r.hours),
      if (r.phone.isNotEmpty)
        _InfoRow(
          icon: Icons.call_outlined,
          value: r.phone,
          onTap: () => _launch(context, Uri(scheme: 'tel', path: r.phone)),
        ),
      if (r.businessEmail != null)
        _InfoRow(
          icon: Icons.mail_outline,
          value: r.businessEmail!,
          onTap: () => _launch(context, Uri(scheme: 'mailto', path: r.businessEmail)),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          r.description.isNotEmpty ? r.description : 'No description has been added yet.',
          style: const TextStyle(height: 1.55, fontSize: 14),
        ),
        if (infoRows.isNotEmpty || hasMap) ...[
          const SizedBox(height: 18),
          SoftCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < infoRows.length; i++) ...[
                        if (i > 0) const SizedBox(height: 14),
                        infoRows[i],
                      ],
                    ],
                  ),
                ),
                if (hasMap) ...[
                  const SizedBox(width: 12),
                  MiniMap(
                    lat: r.lat,
                    lng: r.lng,
                    onTap: () => _launch(context, _directionsUri(r)),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (r.zomatoUrl != null) ...[
          const SizedBox(height: 14),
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
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.value, this.onTap});

  final IconData icon;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: FoodColors.espresso),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: onTap == null ? FoodColors.espresso : FoodColors.brown,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTab extends StatelessWidget {
  const _MenuTab({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final menu = restaurant.menuImage;
    if (menu == null) {
      return const NoticePanel(
        icon: Icons.menu_book_outlined,
        title: 'No menu yet',
        message: 'This restaurant has not added a menu.',
        tag: null,
      );
    }
    return Container(
      height: 420,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoodColors.line),
      ),
      child: RestaurantImage(url: menu, fit: BoxFit.contain),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SoftCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                r.rating > 0 ? r.rating.toStringAsFixed(1) : '–',
                style: displayFont(size: 36, weight: FontWeight.w700),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.star_rounded, color: FoodColors.caramel, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  r.reviewCount > 0
                      ? '${groupedCount(r.reviewCount)} reviews'
                      : 'No reviews yet',
                  style: const TextStyle(color: FoodColors.mute, fontSize: 13.5),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.reviewsPath(r.id)),
                child: const Text(
                  'See all',
                  style: TextStyle(color: FoodColors.brown, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.reviewsPath(r.id)),
          icon: const Icon(Icons.rate_review_outlined, size: 19),
          label: const Text('Read and write reviews'),
        ),
      ],
    );
  }
}

class _PhotosTab extends StatelessWidget {
  const _PhotosTab({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final images = restaurant.images;
    if (images.isEmpty) {
      return const NoticePanel(
        icon: Icons.photo_library_outlined,
        title: 'No photos yet',
        message: 'Photos of this place will show up here.',
        tag: null,
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final url in images)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: RestaurantImage(url: url),
          ),
      ],
    );
  }
}
