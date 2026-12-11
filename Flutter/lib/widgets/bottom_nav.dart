
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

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

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xF01B1B1F)
                : FoodColors.cream.withOpacity(0.97),
            borderRadius: BorderRadius.circular(38),
            border: Border.all(
              color: dark
                  ? const Color(0xFF35353B)
                  : FoodColors.line,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(dark ? 0.35 : 0.12),
                blurRadius: 22,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            children: [
              _item(
                context,
                0,
                Icons.home_outlined,
                Icons.home_rounded,
                'Home',
              ),
              _item(
                context,
                1,
                Icons.explore_outlined,
                Icons.explore,
                'Explore',
              ),
              Expanded(
                child: Center(
                  child: _addButton(context),
                ),
              ),
              _item(
                context,
                2,
                Icons.map_outlined,
                Icons.map_rounded,
                'Map',
              ),
              _item(
                context,
                3,
                Icons.person_outline_rounded,
                Icons.person_rounded,
                'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: 'Add a restaurant',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onAdd,
          customBorder: const CircleBorder(),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dark
                  ? FoodColors.darkAccent
                  : FoodColors.brown,
              boxShadow: [
                BoxShadow(
                  color: FoodColors.darkAccent.withOpacity(0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 27,
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    int i,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = index == i;

    final activeColor =
        dark ? FoodColors.darkAccent : FoodColors.brown;

    final inactiveColor =
        dark ? FoodColors.darkMuted : FoodColors.espresso.withOpacity(0.65);

    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onSelect(i),
            borderRadius: BorderRadius.circular(28),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: 56,
              decoration: BoxDecoration(
                color: active
                    ? activeColor.withOpacity(dark ? 0.22 : 0.13)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    active ? activeIcon : icon,
                    size: 22,
                    color: active ? activeColor : inactiveColor,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.1,
                      fontWeight:
                          active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? activeColor : inactiveColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
