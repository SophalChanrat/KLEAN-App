import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class BudgetInput extends StatelessWidget {
  const BudgetInput({super.key});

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
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: r'$ 0.00',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
