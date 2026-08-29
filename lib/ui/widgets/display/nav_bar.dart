import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class NavBarItem {
  final IconData icon;
  final String label;

  const NavBarItem({required this.icon, required this.label});
}

class KleanNavBar extends StatelessWidget {
  final List<NavBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const KleanNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KleanSpacings.m,
          KleanSpacings.s,
          KleanSpacings.m,
          0,
        ),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: KleanColors.primary,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: KleanColors.shadow.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = index == currentIndex;
              return IconButton(
                tooltip: item.label,
                icon: Icon(
                  item.icon,
                  color: isActive
                      ? KleanColors.textPrimary
                      : KleanColors.textWhite.withValues(alpha: 0.9),
                ),
                onPressed: () => onTap(index),
              );
            }),
          ),
        ),
      ),
    );
  }
}
