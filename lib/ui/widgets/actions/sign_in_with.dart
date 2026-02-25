import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class SignInWith extends StatelessWidget {
  const SignInWith({
    super.key,
    this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData? icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: KleanColors.textWhite,
          foregroundColor: KleanColors.textPrimary,
          elevation: 0,
          side: BorderSide(color: KleanColors.textSecondary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
          ),
          textStyle: KleanTextStyles.label,
        ),
        child: Row(
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Icon(icon, size: 20),
              )
            else
              const SizedBox(width: 36),
            Expanded(
              child: Center(child: Text(label)),
            ),
            const SizedBox(width: 36),
          ],
        ),
      ),
    );
  }
}
