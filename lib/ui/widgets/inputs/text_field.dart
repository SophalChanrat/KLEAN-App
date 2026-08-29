import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class KleanTextField extends StatelessWidget {
  const KleanTextField({
    super.key,
    required this.label,
    this.isObscue = false,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
  });

  final String label;
  final bool isObscue;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: isObscue,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: KleanColors.inactive),
          borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        ),
        labelText: label,
        labelStyle: KleanTextStyles.label.copyWith(
          color: KleanColors.textPrimary,
        ),
      ),
    );
  }
}
