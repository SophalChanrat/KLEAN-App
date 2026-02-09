import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class KleanTextField extends StatelessWidget {
  const KleanTextField({super.key, required this.label, this.isObscue = false});

  final String label;
  final bool isObscue;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: isObscue,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: BorderSide(color: KleanColors.inactive),
          borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        ),
        labelText: label, labelStyle: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary),
      ),
    );
  }
}
