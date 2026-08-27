import 'dart:async';

import 'package:flutter/material.dart';
import 'package:klean_app/models/special_offer.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/home/widgets/special_offer/special_offer_card.dart';
import 'package:klean_app/ui/screens/home/widgets/special_offer/viewmodels/special_offers_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class SpecialOffersSection extends StatefulWidget {
  const SpecialOffersSection({super.key});

  @override
  State<SpecialOffersSection> createState() => _SpecialOffersSectionState();
}

class _SpecialOffersSectionState extends State<SpecialOffersSection> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeSpecialOffersViewModel(),
      child: const _SpecialOffersContent(),
    );
  }
}

class _SpecialOffersContent extends StatefulWidget {
  const _SpecialOffersContent();

  @override
  State<_SpecialOffersContent> createState() => _SpecialOffersContentState();
}

class _SpecialOffersContentState extends State<_SpecialOffersContent> {
  final PageController _pageController = PageController();
  Timer? _autoScrollTimer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) {
        return;
      }

      if (!mounted) {
        return;
      }

      final offersLength = context
          .read<HomeSpecialOffersViewModel>()
          .offers
          .length;
      if (offersLength <= 1) {
        return;
      }

      final nextIndex = (_currentIndex + 1) % offersLength;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeSpecialOffersViewModel>(
      builder: (context, vm, _) {
        final offers = vm.offers.take(3).toList();

        if (_currentIndex >= offers.length && offers.isNotEmpty) {
          _currentIndex = 0;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Special Offers',
                  style: KleanTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: KleanColors.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    context.push(AppRouter.specialOffers);
                  },
                  child: Text(
                    'See more',
                    style: KleanTextStyles.label.copyWith(
                      color: KleanColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: KleanSpacings.s),
            SizedBox(height: 200, child: _buildBody(context, vm, offers)),
            if (offers.length > 1) ...[
              const SizedBox(height: KleanSpacings.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(offers.length, (index) {
                  final isActive = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 6,
                    width: isActive ? 18 : 6,
                    decoration: BoxDecoration(
                      color: isActive
                          ? KleanColors.primary
                          : KleanColors.inactive,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    HomeSpecialOffersViewModel vm,
    List<SpecialOffer> offers,
  ) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Text(
          vm.errorMessage!,
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

    if (offers.isEmpty) {
      return Center(
        child: Text(
          'No promotions yet',
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      itemCount: offers.length,
      onPageChanged: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      itemBuilder: (context, index) {
        final offer = offers[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: GestureDetector(
            onTap: () {
              final restaurantId = offer.restaurantId;
              if (restaurantId == null || restaurantId.isEmpty) return;
              context.push('${AppRouter.restaurantDetails}/$restaurantId');
            },
            child: SpecialOfferCard(offer: offer),
          ),
        );
      },
    );
  }
}
