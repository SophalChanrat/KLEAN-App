import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class Offer extends StatelessWidget {
  const Offer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.local_offer, color: KleanColors.primary),
      title: Text("Offers Available", style: KleanTextStyles.body.copyWith(color: KleanColors.textPrimary, fontWeight: FontWeight.bold)),
      trailing: IconButton(onPressed: (){}, icon: Icon(Icons.arrow_forward_ios, color: KleanColors.textPrimary, size: 14,)),
    );
  }
}