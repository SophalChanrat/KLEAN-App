import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/menu.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class MenuTile extends StatelessWidget {
  const MenuTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Menu", style: KleanTextStyles.body.copyWith(color: KleanColors.textPrimary, fontWeight: FontWeight.bold)),
              AppButton(text: "See more", onPressed: (){}, type: ButtonType.text)
            ],
          ),
          SizedBox(height: KleanSpacings.s),
          Row(
            children: [
              Expanded(child: Menu()),
              SizedBox(width: KleanSpacings.m),
              Expanded(child: Menu()),
            ],
          )
        ],
      ),
    );
  }
}