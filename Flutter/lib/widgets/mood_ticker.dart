
import 'package:flutter/material.dart';

class MoodTicker extends StatefulWidget {
  const MoodTicker({
    super.key,
    required this.onMoodSelected,
  });

  final ValueChanged<String> onMoodSelected;

  @override
  State<MoodTicker> createState() => _MoodTickerState();
}

class _MoodTickerState extends State<MoodTicker>
    with SingleTickerProviderStateMixin {
  static const Color brown = Color(0xFF75451F);
  static const Color cream = Color(0xFFFAF6ED);
  static const Color line = Color(0xFFE8DCCB);

  final GlobalKey _groupKey = GlobalKey();

  late final AnimationController _controller;

  double _groupWidth = 0;
  double _baseOffset = 0;

  bool _measureScheduled = false;
  bool _isDragging = false;

  String? _selectedMood;

  static const List<_MoodItem> _moods = [
    _MoodItem(
      label: 'Quick Bites',
      query: 'snacks',
      icon: Icons.lunch_dining_rounded,
    ),
    _MoodItem(
      label: 'Fine Dine',
      query: 'fine dining',
      icon: Icons.room_service_rounded,
    ),
    _MoodItem(
      label: 'Cafe Vibes',
      query: 'cafe',
      icon: Icons.coffee_rounded,
    ),
    _MoodItem(
      label: 'Late Night',
      query: 'late night',
      icon: Icons.nightlight_round,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
  }

  double get _currentOffset {
    if (_groupWidth <= 0) return 0;

    return (_baseOffset +
            _controller.value * _groupWidth) %
        _groupWidth;
  }

  void _measureGroup() {
    if (_measureScheduled) return;

    _measureScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;

      if (!mounted) return;

      final renderObject =
          _groupKey.currentContext?.findRenderObject();

      if (renderObject is! RenderBox ||
          !renderObject.hasSize) {
        return;
      }

      final width = renderObject.size.width;

      if (width <= 0) return;

      if ((_groupWidth - width).abs() > 0.5) {
        setState(() {
          _groupWidth = width;
          _baseOffset = 0;
        });

        _controller
          ..stop()
          ..value = 0;

        _resumeAutoScroll();
      }
    });
  }

  void _pauseAutoScroll() {
    if (_groupWidth <= 0) return;

    _baseOffset = _currentOffset;

    _controller
      ..stop()
      ..value = 0;
  }

  void _resumeAutoScroll() {
    if (!mounted ||
        _groupWidth <= 0 ||
        _isDragging ||
        _controller.isAnimating) {
      return;
    }

    _controller.repeat();
  }

  void _onDragStart(DragStartDetails details) {
    _isDragging = true;
    _pauseAutoScroll();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_groupWidth <= 0) return;

    setState(() {
      _baseOffset =
          (_baseOffset - details.delta.dx) % _groupWidth;

      if (_baseOffset < 0) {
        _baseOffset += _groupWidth;
      }
    });
  }

  void _onDragEnd(DragEndDetails details) {
    _isDragging = false;
    _resumeAutoScroll();
  }

  void _onDragCancel() {
    _isDragging = false;
    _resumeAutoScroll();
  }

  void _selectMood(_MoodItem mood) {
    final alreadySelected = _selectedMood == mood.label;

    setState(() {
      _selectedMood =
          alreadySelected ? null : mood.label;
    });

    widget.onMoodSelected(
      alreadySelected ? '' : mood.query,
    );
  }

  Widget _buildChip(_MoodItem mood) {
    final selected = _selectedMood == mood.label;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: () => _selectMood(mood),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 19,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: selected ? brown : cream,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: selected ? brown : line,
              ),
              boxShadow: [
                BoxShadow(
                  color: brown.withOpacity(0.07),
                  blurRadius: 7,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  mood.icon,
                  size: 22,
                  color: selected ? cream : brown,
                ),
                const SizedBox(width: 8),
                Text(
                  mood.label,
                  style: TextStyle(
                    color: selected ? cream : brown,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroup({Key? key}) {
    return Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final mood in _moods) _buildChip(mood),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _measureGroup();

    return SizedBox(
      height: 66,
      child: ClipRect(
        child: MouseRegion(
          onEnter: (_) => _pauseAutoScroll(),
          onExit: (_) => _resumeAutoScroll(),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            onHorizontalDragCancel: _onDragCancel,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final offset = _currentOffset;

                return Transform.translate(
                  offset: Offset(-offset, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildGroup(key: _groupKey),
                      _buildGroup(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MoodItem {
  const _MoodItem({
    required this.label,
    required this.query,
    required this.icon,
  });

  final String label;
  final String query;
  final IconData icon;
}
