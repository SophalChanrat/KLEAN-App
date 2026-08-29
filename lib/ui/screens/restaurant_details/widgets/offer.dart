import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/theme/theme.dart';

class Offer extends StatelessWidget {
  final int offerCount;
  final String? restaurantId;

  const Offer({super.key, this.offerCount = 0, this.restaurantId});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.local_offer, color: KleanColors.primary),
      title: Text(
        offerCount > 0 ? 'Offers Available ($offerCount)' : 'No Offers Yet',
        style: KleanTextStyles.body.copyWith(
          color: KleanColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: IconButton(
        onPressed: () => context.push(
          AppRouter.specialOffers,
          extra: {'restaurantId': restaurantId},
        ),
        icon: const Icon(
          Icons.arrow_forward_ios,
          color: KleanColors.textPrimary,
          size: 14,
        ),
      ),
    );
  }
}
