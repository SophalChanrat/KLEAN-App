import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class Menu extends StatelessWidget {
  const Menu({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Image(image: AssetImage('assets/images/pizza_res.png'), fit: BoxFit.cover),
        SizedBox(height: KleanSpacings.s),
        Padding(
          padding: const EdgeInsets.only(left: KleanSpacings.s, right: KleanSpacings.s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Menu name", style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary)),
              SizedBox(width: KleanSpacings.m),
              Text("2\$", style: KleanTextStyles.label.copyWith(color: KleanColors.primary)),
            ],
          ),
        )
      ],
    );
  }
}