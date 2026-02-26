import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

enum ButtonType { primary, secondary, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonType type;
  final Color color;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.color = KleanColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final bool isText = type == ButtonType.text;
    final bool isPrimary = type == ButtonType.primary;

    if (isText) {
      return _buildTextBtn();
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: isPrimary ? _buildPrimary() : _buildSecondary(),
    );
  }

  Widget _buildPrimary() {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: KleanColors.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KleanSpacings.radius),
        ),
      ),
      child: Text(text, style: KleanTextStyles.body),
    );
  }

  Widget _buildSecondary() {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: KleanColors.primary,
        side: BorderSide(color: KleanColors.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KleanSpacings.radius),
        ),
      ),
      child: Text(text, style: KleanTextStyles.body),
    );
  }
  Widget _buildTextBtn() {
  return TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero, // looks like normal text
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      text,
      style: KleanTextStyles.label.copyWith(
        color: color,
      ),
    ),
  );
}

}
