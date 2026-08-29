import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class SignInWith extends StatelessWidget {
  const SignInWith({
    super.key,
    this.icon,
    this.iconWidget,
    required this.label,
    required this.onPressed,
    this.iconColor,
    this.isLoading = false,
  });
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: KleanColors.textWhite,
          foregroundColor: KleanColors.textPrimary,
          elevation: 0,
          side: const BorderSide(color: KleanColors.textSecondary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
          ),
          textStyle: KleanTextStyles.label,
        ),
        child: Row(
          children: [
            if (iconWidget != null)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: SizedBox(width: 20, height: 20, child: iconWidget),
              )
            else if (icon != null)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Icon(icon, size: 20, color: iconColor),
              )
            else
              const SizedBox(width: 36),
            Expanded(child: Center(child: Text(label))),
            const SizedBox(width: 36),
          ],
        ),
      ),
    );
  }
}
