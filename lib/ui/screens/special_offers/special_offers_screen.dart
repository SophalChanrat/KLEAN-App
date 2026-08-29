import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/special_offers/viewmodels/special_offers_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/custom_filter_tab.dart';
import 'package:klean_app/ui/screens/special_offers/widgets/special_offer_card.dart';
import 'package:provider/provider.dart';

class SpecialOffersScreen extends StatefulWidget {
  final String? restaurantId;

  const SpecialOffersScreen({super.key, this.restaurantId});

  @override
  State<SpecialOffersScreen> createState() => _SpecialOffersScreenState();
}

class _SpecialOffersScreenState extends State<SpecialOffersScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SpecialOffersViewModel(restaurantId: widget.restaurantId),
      child: Scaffold(
        backgroundColor: KleanColors.primary,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Scrollable yellow header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KleanSpacings.m,
                    vertical: KleanSpacings.l,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                        color: KleanColors.textPrimary,
                      ),
                      const SizedBox(width: KleanSpacings.s),
                      Text(
                        'Special Offers',
                        style: KleanTextStyles.heading.copyWith(
                          fontWeight: FontWeight.bold,
                          color: KleanColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // White list area
              SliverFillRemaining(
                hasScrollBody: true,
                child: Container(
                  decoration: const BoxDecoration(
                    color: KleanColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(KleanSpacings.l),
                    child: Consumer<SpecialOffersViewModel>(
                      builder: (context, vm, _) {
                        final tabs = vm.tabs;
                        if (_selectedTabIndex >= tabs.length) {
                          _selectedTabIndex = 0;
                        }

                        final selectedTab = tabs[_selectedTabIndex];
                        final offers = vm.offersForTab(selectedTab);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(tabs.length, (index) {
                                  final tab = tabs[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      right: KleanSpacings.xs,
                                    ),
                                    child: CustomFilterTab(
                                      label: vm.tabLabel(tab),
                                      isSelected: _selectedTabIndex == index,
                                      onTap: () {
                                        setState(() {
                                          _selectedTabIndex = index;
                                        });
                                      },
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const SizedBox(height: KleanSpacings.l),
                            if (vm.isLoading)
                              const Expanded(
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (vm.errorMessage != null)
                              Expanded(
                                child: Center(
                                  child: Text(
                                    vm.errorMessage!,
                                    style: KleanTextStyles.label.copyWith(
                                      color: KleanColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else if (offers.isEmpty)
                              Expanded(
                                child: Center(
                                  child: Text(
                                    'No valid promotions available',
                                    style: KleanTextStyles.label.copyWith(
                                      color: KleanColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Expanded(
                                child: ListView.builder(
                                  itemCount: offers.length,
                                  padding: const EdgeInsets.only(
                                    bottom: KleanSpacings.l,
                                  ),
                                  itemBuilder: (context, index) {
                                    final offer = offers[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: KleanSpacings.m,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          if (offer.restaurantId.isEmpty) {
                                            return;
                                          }
                                          context.push(
                                            '${AppRouter.restaurantDetails}/${offer.restaurantId}',
                                          );
                                        },
                                        child: SpecialOfferCard(
                                          name: offer.name,
                                          rating: offer.rating,
                                          distance: offer.distance,
                                          priceRange: offer.priceRange,
                                          imageUrl: offer.imageUrl,
                                          badgeColor: offer.badgeColor,
                                          discount: offer.discount,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
