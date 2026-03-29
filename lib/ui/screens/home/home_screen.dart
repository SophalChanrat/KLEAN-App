import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/home/widgets/category/category_row.dart';
import 'package:klean_app/ui/screens/home/widgets/recommendation/recommendation_section.dart';
import 'package:klean_app/ui/screens/home/widgets/restaurant/restaurant_section.dart';
import 'package:klean_app/ui/screens/home/widgets/top_bar.dart';
import 'package:klean_app/ui/screens/home/widgets/special_offer/special_offers_section.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/dialogs/location_permission_dialog.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';
import 'package:klean_app/ui/widgets/inputs/search_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _didShowLocationDialog = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didShowLocationDialog) return;
    _didShowLocationDialog = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showLocationPermissionDialogIfNeeded(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    const navBarVisualHeight = 64.0;
    const navBarVerticalPadding = KleanSpacings.s;
    final navBarReservedSpace =
        navBarVisualHeight + navBarVerticalPadding + bottomInset;

    return Scaffold(
      backgroundColor: KleanColors.textWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: navBarReservedSpace),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 220,
                            color: KleanColors.primary,
                          ),
                        ),
                        Positioned.fill(
                          top: 200,
                          child: Container(
                            decoration: BoxDecoration(
                              color: KleanColors.textWhite,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(
                                  KleanSpacings.radiusLarge,
                                ),
                                topRight: Radius.circular(
                                  KleanSpacings.radiusLarge,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(KleanSpacings.m),
                          child: Column(
                            children: [
                              SafeArea(
                                bottom: false,
                                minimum: const EdgeInsets.only(
                                  top: KleanSpacings.xs,
                                ),
                                child: TopBar(),
                              ),
                              SizedBox(height: KleanSpacings.m),
                              KleanSearchBar(
                                readOnly: true,
                                onTap: () {
                                  context.go(AppRouter.explore);
                                },
                              ),
                              SizedBox(height: KleanSpacings.l),
                              SpecialOffersSection(),
                              SizedBox(height: KleanSpacings.l),
                              CategoryRow(),
                              SizedBox(height: KleanSpacings.l),
                              RecommendationSection(),
                              SizedBox(height: KleanSpacings.l),
                              RestaurantSection(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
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
                currentIndex: 0,
                onTap: (index) {
                  context.go(AppRouter.routeForBottomTab(index));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
