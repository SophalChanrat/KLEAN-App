import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';

/// Hosts the five bottom-tab branches and the one nav bar they share.
///
/// The item list used to be copy-pasted into all five tab screens, and each
/// used `context.go`, which replaces the whole stack — losing scroll position,
/// in-flight loads and the chat transcript on every tab switch. The
/// indexedStack branch keeps each tab's navigator alive instead.
class KleanShell extends StatelessWidget {
  const KleanShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<NavBarItem> _items = [
    NavBarItem(icon: Icons.home, label: 'Home'),
    NavBarItem(icon: Icons.search, label: 'Search'),
    NavBarItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
    NavBarItem(icon: Icons.favorite_border, label: 'Favourite'),
    NavBarItem(icon: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: KleanNavBar(
        items: _items,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          // Tapping the active tab pops it back to its root, the platform
          // convention.
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
