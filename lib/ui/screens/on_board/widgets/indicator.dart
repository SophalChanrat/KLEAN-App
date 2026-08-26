import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class Indicator extends StatelessWidget {
  final int currentIndex;
  final int totalPages;

  const Indicator({
    super.key,
    required this.currentIndex,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        totalPages,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: currentIndex == index ? 10 : 8,
          height: currentIndex == index ? 10 : 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentIndex == index
                ? KleanColors.primary
                : KleanColors.inactive,
          ),
        ),
      ),
    );
  }
}
