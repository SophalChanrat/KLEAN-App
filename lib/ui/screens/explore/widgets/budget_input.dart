import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class BudgetInput extends StatelessWidget {
  const BudgetInput({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Set Budget',
          style: KleanTextStyles.body.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: KleanSpacings.l),
        Expanded(
          child: Container(
            height: 36,
            decoration: BoxDecoration(
              color: KleanColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: KleanColors.inactive),
            ),
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlignVertical: TextAlignVertical.center,
              textInputAction: TextInputAction.done,
              onSubmitted: onSubmitted,
              decoration: const InputDecoration(
                prefixText: r'$ ',
                hintText: '0.00',
                hintStyle: TextStyle(color: KleanColors.textSecondary),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
