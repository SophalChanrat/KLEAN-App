import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class About extends StatelessWidget {
  const About({super.key});

  @override
  Widget build(BuildContext context) {
    return  Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Dumpling", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: KleanColors.primary)),
              Row(
                children: [
                  Icon(Icons.star, color: KleanColors.primary, size: 16),
                  SizedBox(width: KleanSpacings.xs),
                  Text("4.8", style: KleanTextStyles.body.copyWith(color: KleanColors.textPrimary)),
                ],
              )
            ],
          ),
          SizedBox(height: KleanSpacings.m),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("About", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: KleanColors.textPrimary)),
              SizedBox(height: KleanSpacings.s),
              Center(
                child: Text(
                  "This is a good food",
                  style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}