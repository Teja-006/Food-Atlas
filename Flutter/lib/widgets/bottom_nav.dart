import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Bottom bar from the design: Home, Explore, a raised "+" action, Map, Account.
/// [index] is 0..3 for the four tabs; "+" is an action, not a tab.
class FoodBottomBar extends StatelessWidget {
  const FoodBottomBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onAdd,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? FoodColors.darkAccent : FoodColors.brown;
    return Container(
      decoration: BoxDecoration(
        color: dark ? FoodColors.darkSurface : FoodColors.cream,
        border: Border(top: BorderSide(color: dark ? FoodColors.darkLine : FoodColors.line)),
        boxShadow: [
          BoxShadow(color: Color(0x0F3B2416), blurRadius: 20, offset: Offset(0, -6)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              _item(context, 0, Icons.home_outlined, Icons.home_rounded, 'Home'),
              _item(context, 1, Icons.explore_outlined, Icons.explore, 'Explore'),
              Expanded(
                child: Center(
                  child: Semantics(
                    button: true,
                    label: 'Add a restaurant',
                    child: GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: dark
                                ? [const Color(0xFFE49378), FoodColors.darkAccent]
                                : [FoodColors.brownLight, FoodColors.brown],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: FoodColors.brown.o(0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                ),
              ),
              _item(context, 2, Icons.map_outlined, Icons.map, 'Map'),
              _item(context, 3, Icons.person_outline, Icons.person, 'Account'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int i, IconData icon, IconData activeIcon, String label) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? FoodColors.darkAccent : FoodColors.brown;
    final active = index == i;
    final color = active
        ? (dark ? FoodColors.darkAccent : FoodColors.brown)
        : (dark ? FoodColors.darkMuted : FoodColors.espresso.o(0.62));
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkResponse(
          onTap: () => onSelect(i),
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(active ? activeIcon : icon, size: 24, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
