import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/custom_header.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';
import 'package:klean_app/ui/widgets/inputs/search_bar.dart';
import 'package:klean_app/ui/screens/explore/widgets/history_tile.dart';
import 'package:klean_app/ui/screens/explore/widgets/budget_input.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light gray background
      body: SafeArea(
        bottom: false,
        top: false,
        child: Stack(
          children: [
            Column(
              children: [
                const CustomHeader(
                  title: 'Explore',
                  subtitle: 'Explore your favorite food here',
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(KleanSpacings.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search bar row
                        Row(
                          children: [
                            const Expanded(child: KleanSearchBar()),
                            const SizedBox(width: KleanSpacings.m),
                            const Icon(
                              Icons.tune,
                              color: Colors.grey,
                              size: 30,
                            ),
                          ],
                        ),
                        const SizedBox(height: KleanSpacings.l),

                        // Recent searches title
                        Text(
                          'Recent searches',
                          style: KleanTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: KleanSpacings.m),

                        // Recent searches list
                        const HistoryTile(label: 'Burger King'),
                        const HistoryTile(label: 'Vegan Restaurant'),
                        const HistoryTile(label: 'Burger King'),

                        const SizedBox(height: KleanSpacings.xl),

                        // Set Budget row
                        const BudgetInput(),

                        const SizedBox(height: 100), // padding for bottom nav
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Bottom Nav Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: KleanNavBar(
                  items: const [
                    NavBarItem(icon: Icons.home, label: 'Home'),
                    NavBarItem(icon: Icons.search, label: 'Search'),
                    NavBarItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
                    NavBarItem(icon: Icons.favorite_border, label: 'Favourite'),
                    NavBarItem(icon: Icons.person, label: 'Profile'),
                  ],
                  currentIndex: 1, // Search tab selected
                  onTap: (index) {
                    context.go(AppRouter.routeForBottomTab(index));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
