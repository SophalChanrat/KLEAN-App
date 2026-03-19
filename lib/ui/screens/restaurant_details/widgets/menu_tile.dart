import 'package:flutter/material.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class MenuTile extends StatelessWidget {
  final List<Menu> menus;
  const MenuTile({super.key, required this.menus});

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
              AppButton(text: 'See more', onPressed: () {}, type: ButtonType.text),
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
                .map((m) => MenuCard(
                      itemName: m.itemName,
                      price: m.price,
                      imageUrl: m.imageUrl,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
