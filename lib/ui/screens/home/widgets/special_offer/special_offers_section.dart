import 'dart:async';

import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/home/widgets/special_offer/special_offer_card.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class SpecialOffersSection extends StatefulWidget {
  const SpecialOffersSection({super.key});

  @override
  State<SpecialOffersSection> createState() => _SpecialOffersSectionState();
}

class _SpecialOffersSectionState extends State<SpecialOffersSection> {
  final PageController _pageController = PageController();
  final List<SpecialOfferItem> _offers = const [
    SpecialOfferItem(
      title: 'Roasted Pork',
      subtitle: 'Juicy slices with fresh greens.',
      price: '\$25',
      details: 'Slow cooked, rich glaze, and crisp veggies.',
      gradient: [Color(0xFFFFD89B), Color(0xFFFF9A3C)],
      badgeColor: Color(0xFFF57C00),
      imageTint: Color(0xFFFFC78A),
    ),
    SpecialOfferItem(
      title: 'Fried Rice',
      subtitle: 'Savory mix with sunny egg.',
      price: '\$10',
      details: 'Smoky wok, tender meat, and herbs.',
      gradient: [Color(0xFFFFE7C6), Color(0xFFFFB04C)],
      badgeColor: Color(0xFFF39C12),
      imageTint: Color(0xFFFFD8A4),
    ),
    SpecialOfferItem(
      title: 'Spicy Noodles',
      subtitle: 'Bold heat with crisp toppings.',
      price: '\$12',
      details: 'Chili oil, sesame crunch, and lime.',
      gradient: [Color(0xFFFFD5C2), Color(0xFFFF7B54)],
      badgeColor: Color(0xFFF05A28),
      imageTint: Color(0xFFFFB59D),
    ),
  ];

  Timer? _autoScrollTimer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) {
        return;
      }
      final nextIndex = (_currentIndex + 1) % _offers.length;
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
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _offers.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: SpecialOfferCard(offer: _offers[index]),
              );
            },
          ),
        ),
        const SizedBox(height: KleanSpacings.s),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_offers.length, (index) {
            final isActive = index == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: isActive ? 18 : 6,
              decoration: BoxDecoration(
                color: isActive ? KleanColors.primary : KleanColors.inactive,
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }
}
