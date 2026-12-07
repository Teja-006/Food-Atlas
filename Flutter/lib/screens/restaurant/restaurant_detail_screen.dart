import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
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
            return Stack(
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
                SafeArea(child: _BackButton()),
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
    messenger.showSnackBar(SnackBar(content: Text('This link is not available.')));
    return;
  }
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text('Could not open the link.')));
    }
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text('Could not open the link.')));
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
      padding: EdgeInsets.all(12),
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
            color: context.foodCard.o(0.92),
          ),
          child: Icon(icon, size: 20, color: color ?? context.foodText),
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

  String _shareMessage() {
    final r = widget.restaurant;
    return [
      'Check out ${r.name} on Food Atlas!',
      if (r.address.isNotEmpty) r.address,
      if (kIsWeb) Uri.base.toString(),
    ].join('\n');
  }

  Uri _sharePageUri() {
    // On Flutter Web this is the exact restaurant URL currently open,
    // including the route/hash used by the app.
    return Uri.base;
  }

  Future<void> _share() async {
    if (kIsWeb) {
      await _showWebShareOptions();
      return;
    }

    final r = widget.restaurant;
    try {
      await SharePlus.instance.share(
        ShareParams(
          title: r.name,
          subject: 'Check out ${r.name} on Food Atlas',
          text: _shareMessage(),
        ),
      );
    } catch (_) {
      if (mounted) {
        showFoodSnack(context, 'Could not open the share menu. Please try again.');
      }
    }
  }

  Future<void> _showWebShareOptions() async {
    final r = widget.restaurant;
    final pageUrl = _sharePageUri().toString();
    final message = [
      'Check out ${r.name} on Food Atlas!',
      if (r.address.isNotEmpty) r.address,
      pageUrl,
    ].join('\n');

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.foodCard,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final options = <({String label, IconData icon, Color color, Uri uri})>[
          (
            label: 'WhatsApp',
            icon: Icons.chat_rounded,
            color: const Color(0xFF25D366),
            uri: Uri.https('wa.me', '/', {'text': message}),
          ),
          (
            label: 'Email',
            icon: Icons.email_outlined,
            color: const Color(0xFFEA4335),
            uri: Uri(
              scheme: 'mailto',
              queryParameters: {
                'subject': 'Check out ${r.name} on Food Atlas',
                'body': message,
              },
            ),
          ),
          (
            label: 'Facebook',
            icon: Icons.facebook,
            color: const Color(0xFF1877F2),
            uri: Uri.https('www.facebook.com', '/sharer/sharer.php', {
              'u': pageUrl,
            }),
          ),
          (
            label: 'X',
            icon: Icons.close_rounded,
            color: context.foodText,
            uri: Uri.https('twitter.com', '/intent/tweet', {
              'text': 'Check out ${r.name} on Food Atlas!',
              'url': pageUrl,
            }),
          ),
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Share restaurant',
                        style: displayFont(size: 20, weight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  r.name,
                  style: TextStyle(
                    color: context.foodMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.82,
                  children: [
                    for (final option in options)
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _launch(context, option.uri);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: option.color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                option.icon,
                                color: option.color,
                                size: 25,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              option.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        try {
                          await Clipboard.setData(
                            ClipboardData(text: pageUrl),
                          );
                          if (mounted) {
                            showFoodSnack(context, 'Restaurant link copied');
                          }
                        } catch (_) {
                          if (mounted) {
                            showFoodSnack(context, 'Could not copy the link');
                          }
                        }
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: context.foodSoftSurface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.link_rounded,
                              color: context.foodText,
                              size: 25,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Copy link',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
                      colors: [context.foodText.o(0.45), Colors.transparent],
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
                    Spacer(),
                    ListenableBuilder(
                      listenable: savedPlacesStore,
                      builder: (context, _) {
                        final saved = savedPlacesStore.contains(r.id);
                        return _RoundButton(
                          icon: saved ? Icons.favorite : Icons.favorite_border,
                          tooltip: saved ? 'Remove from saved' : 'Save place',
                          color: saved ? context.foodDanger : context.foodText,
                          onTap: () => toggleSaved(context, r),
                        );
                      },
                    ),
                    SizedBox(width: 10),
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
                  decoration: BoxDecoration(
                    color: context.foodBackground,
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
                          duration: Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(horizontal: 3),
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
          padding: EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.name, style: displayFont(size: 29, weight: FontWeight.w700)),
              SizedBox(height: 10),
              _RatingRow(restaurant: r),
              if (joinDistinct([r.cuisine, r.category]).isNotEmpty) ...[
                SizedBox(height: 10),
                Text(
                  joinDistinct([r.cuisine, r.category]),
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
              if (r.address.isNotEmpty) ...[
                SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(Icons.location_on_outlined, size: 17, color: context.foodPrimary),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(r.address, style: TextStyle(fontSize: 13.5, height: 1.35)),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 16),
              _ActionRow(
                restaurant: r,
                onDirections: () => _launch(context, _directionsUri(r)),
                onShare: _share,
              ),
              SizedBox(height: 18),
              _TabBar(
                selected: _tab,
                onSelect: (t) => setState(() => _tab = t),
              ),
              SizedBox(height: 16),
              AnimatedSwitcher(
                duration: Duration(milliseconds: 220),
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
            padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: context.foodAccent.o(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, size: 16, color: context.foodAccent),
                SizedBox(width: 3),
                Text(
                  r.rating.toStringAsFixed(1),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
        ],
        Text(
          r.reviewCount > 0 ? '(${compactCount(r.reviewCount)} reviews)' : 'No reviews yet',
          style: TextStyle(color: context.foodMuted, fontSize: 13),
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
        SizedBox(width: 8),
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
        SizedBox(width: 8),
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
    final fg = filled ? Colors.white : context.foodText;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: filled ? null : context.foodCard,
          gradient: filled
              ? LinearGradient(colors: [context.foodPrimaryLight, context.foodPrimary])
              : null,
          border: filled ? null : Border.all(color: context.foodBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: fg),
            SizedBox(width: 6),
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
      padding: EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.foodBorder)),
      ),
      child: Row(
        children: [
          for (final t in _Tab.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(t),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 180),
                  padding: EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == t ? context.foodSoftSurface : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _labels[t]!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected == t ? FontWeight.w800 : FontWeight.w600,
                      color: selected == t ? context.foodText : context.foodMuted,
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
          style: TextStyle(height: 1.55, fontSize: 14),
        ),
        if (infoRows.isNotEmpty || hasMap) ...[
          SizedBox(height: 18),
          SoftCard(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < infoRows.length; i++) ...[
                        if (i > 0) SizedBox(height: 14),
                        infoRows[i],
                      ],
                    ],
                  ),
                ),
                if (hasMap) ...[
                  SizedBox(width: 12),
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
        if (r.zomatoUrl != null || r.swiggyUrl != null) ...[
          SizedBox(height: 14),
          _OnlineOrderButton(restaurant: r),
        ],
      ],
    );
  }
}

class _OnlineOrderButton extends StatelessWidget {
  const _OnlineOrderButton({required this.restaurant});

  final Restaurant restaurant;

  Future<void> _openOrderOptions(BuildContext context) async {
    final options = <({String label, String url})>[
      if (restaurant.zomatoUrl != null)
        (label: 'Order on Zomato', url: restaurant.zomatoUrl!),
      if (restaurant.swiggyUrl != null)
        (label: 'Order on Swiggy', url: restaurant.swiggyUrl!),
    ];

    if (options.isEmpty) return;

    if (options.length == 1) {
      await _launch(context, Uri.tryParse(options.first.url));
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.foodCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose an ordering app',
                  style: displayFont(size: 19, weight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                for (final option in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.delivery_dining,
                      color: Color(0xFFB6F45B),
                    ),
                    title: Text(option.label),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _launch(context, Uri.tryParse(option.url));
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openOrderOptions(context),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF202020),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFF383838)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delivery_dining,
              color: Color(0xFFB6F45B),
              size: 22,
            ),
            SizedBox(width: 9),
            Text(
              'Online Order',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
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
          Icon(icon, size: 20, color: context.foodText),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: onTap == null ? context.foodText : context.foodPrimary,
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
        border: Border.all(color: context.foodBorder),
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
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                r.rating > 0 ? r.rating.toStringAsFixed(1) : '–',
                style: displayFont(size: 36, weight: FontWeight.w700),
              ),
              SizedBox(width: 6),
              Icon(Icons.star_rounded, color: context.foodAccent, size: 28),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  r.reviewCount > 0
                      ? '${groupedCount(r.reviewCount)} reviews'
                      : 'No reviews yet',
                  style: TextStyle(color: context.foodMuted, fontSize: 13.5),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.reviewsPath(r.id)),
                child: Text(
                  'See all',
                  style: TextStyle(color: context.foodPrimary, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.reviewsPath(r.id)),
          icon: Icon(Icons.rate_review_outlined, size: 19),
          label: Text('Read and write reviews'),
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
