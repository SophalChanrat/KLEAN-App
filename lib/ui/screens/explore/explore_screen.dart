import 'package:flutter/material.dart';
import 'package:klean_app/services/search_service.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/custom_header.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';
import 'package:klean_app/ui/widgets/inputs/search_bar.dart';
import 'package:klean_app/ui/screens/explore/widgets/history_tile.dart';
import 'package:klean_app/ui/screens/explore/widgets/budget_input.dart';
import 'package:klean_app/ui/screens/explore/viewmodels/explore_search_viewmodel.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ExploreSearchViewModel _viewModel = ExploreSearchViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openResult(SearchResultItem result) async {
    await _viewModel.recordRecentFromResult(result);

    if (result.type == SearchResultType.restaurant) {
      final restaurantId = (result.restaurantId ?? '').trim();
      if (restaurantId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This result has no restaurant ID.')),
        );
        return;
      }
      await context.push('${AppRouter.restaurantDetails}/$restaurantId');
      await _viewModel.loadRecentSearches();
      return;
    }

    final restaurantId = (result.restaurantId ?? '').trim();
    final menuId = (result.menuId ?? '').trim();
    if (restaurantId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This food item has no restaurant ID.')),
      );
      return;
    }

    await context.push(
      AppRouter.menu,
      extra: {'restaurantId': restaurantId, 'menuItemId': menuId},
    );
    await _viewModel.loadRecentSearches();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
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
                            Row(
                              children: [
                                Expanded(
                                  child: KleanSearchBar(
                                    controller: _viewModel.searchController,
                                    onChanged: _viewModel.onSearchChanged,
                                    onSubmitted: _viewModel.onSearchSubmitted,
                                  ),
                                ),
                                const SizedBox(width: KleanSpacings.m),
                                const Icon(
                                  Icons.tune,
                                  color: Colors.grey,
                                  size: 30,
                                ),
                              ],
                            ),
                            if (_viewModel.isSearching)
                              const Padding(
                                padding: EdgeInsets.only(top: KleanSpacings.s),
                                child: LinearProgressIndicator(minHeight: 2),
                              ),
                            const SizedBox(height: KleanSpacings.l),
                            if (_viewModel.results.isNotEmpty)
                              Container(
                                decoration: BoxDecoration(
                                  color: KleanColors.textWhite,
                                  borderRadius: BorderRadius.circular(
                                    KleanSpacings.radiusLarge,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _viewModel.results.length,
                                  separatorBuilder: (_, __) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    final item = _viewModel.results[index];
                                    final icon =
                                        item.type == SearchResultType.restaurant
                                        ? Icons.storefront
                                        : Icons.restaurant_menu;
                                    return ListTile(
                                      leading: Icon(
                                        icon,
                                        color: KleanColors.primary,
                                      ),
                                      title: Text(item.title),
                                      subtitle: Text(item.subtitle),
                                      onTap: () => _openResult(item),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: KleanSpacings.l),
                            Text(
                              'Recent searches',
                              style: KleanTextStyles.body.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: KleanSpacings.m),
                            if (_viewModel.recentSearches.isEmpty)
                              Text(
                                'No recent searches yet',
                                style: KleanTextStyles.label.copyWith(
                                  color: KleanColors.textSecondary,
                                ),
                              )
                            else
                              ..._viewModel.recentSearches.map(
                                (term) => HistoryTile(
                                  label: term,
                                  onTap: () =>
                                      _viewModel.onRecentSearchTap(term),
                                  onClear: () =>
                                      _viewModel.removeRecentSearch(term),
                                ),
                              ),
                            const SizedBox(height: KleanSpacings.xl),
                            BudgetInput(
                              controller: _viewModel.budgetController,
                              onSubmitted: (value) async {
                                final success = await _viewModel
                                    .setBudgetFromInput(value);
                                if (!context.mounted) return;

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      success
                                          ? (value.trim().isEmpty
                                                ? 'Budget cleared.'
                                                : 'Budget saved.')
                                          : 'Please enter a valid budget amount.',
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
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
                        NavBarItem(
                          icon: Icons.chat_bubble_outline,
                          label: 'Chat',
                        ),
                        NavBarItem(
                          icon: Icons.favorite_border,
                          label: 'Favourite',
                        ),
                        NavBarItem(icon: Icons.person, label: 'Profile'),
                      ],
                      currentIndex: 1,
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
      },
    );
  }
}
