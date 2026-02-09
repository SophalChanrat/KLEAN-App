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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (icon != null)
              Positioned(
                left: 16,
                child: Icon(icon, size: 20),
              ),
            Center(child: Text(label)),
            Text("")
          ],
        ),
      ),
    );
  }
}
