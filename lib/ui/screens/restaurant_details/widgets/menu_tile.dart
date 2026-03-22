import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class MenuTile extends StatelessWidget {
  final List<Menu> menus;
  final String? restaurantId;
  final String? restaurantName;
  final double? Function(Menu menu)? discountedPriceForMenu;

  const MenuTile({
    super.key,
    required this.menus,
    this.restaurantId,
    this.restaurantName,
    this.discountedPriceForMenu,
  });

  @override
  Widget build(BuildContext context) {
    if (menus.isEmpty) return const SizedBox.shrink();
    // Show at most 4 items in a 2-column grid
    final displayed = menus.take(4).toList();
    return Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menu',
                style: KleanTextStyles.body.copyWith(
                  color: KleanColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppButton(
                text: 'See more',
                onPressed: () {
                  final id = restaurantId?.trim();
                  if (id == null || id.isEmpty) return;

                  context.push(
                    AppRouter.menu,
                    extra: {
                      'restaurantId': id,
                      'restaurantName': restaurantName,
                    },
                  );
                },
                type: ButtonType.text,
              ),
            ],
          ),
          SizedBox(height: KleanSpacings.s),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: KleanSpacings.m,
            mainAxisSpacing: KleanSpacings.m,
            childAspectRatio: 1.0,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: displayed
                .map((m) {
                  final discounted = discountedPriceForMenu?.call(m);
                  return MenuCard(
                    itemName: m.itemName,
                    price: m.price,
                    discountedPrice: discounted,
                    imageUrl: m.imageUrl,
                    onTap: () {
                      context.push(
                        AppRouter.food,
                        extra: {
                          'title': m.itemName,
                          'description': m.description.isNotEmpty
                              ? m.description
                              : (m.category ?? 'Menu item'),
                          'imageUrl': (m.imageUrl?.trim().isNotEmpty ?? false)
                              ? m.imageUrl!
                              : 'assets/images/restaurant_test.png',
                          'price': discounted ?? m.price,
                          'foodRating': 0.0,
                          'cookTime': '10 - 20 mins',
                          'restaurantId': restaurantId,
                          'menuId': m.menuId,
                        },
                      );
                    },
                  );
                })
                .toList(),
          ),
        ],
      ),
    );
  }
}
