import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class About extends StatelessWidget {
  final String title;
  final String description;
  final double rating;

  const About({
    super.key,
    required this.title,
    required this.description,
    this.rating = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KleanSpacings.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: KleanColors.primary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: KleanColors.primary, size: 16),
                  const SizedBox(width: KleanSpacings.xs),
                  Text(
                    rating.toStringAsFixed(1),
                    style: KleanTextStyles.body.copyWith(
                      color: KleanColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: KleanSpacings.m),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "About",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: KleanColors.textPrimary,
                ),
              ),
              const SizedBox(height: KleanSpacings.s),
              Center(
                child: Text(
                  description,
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
