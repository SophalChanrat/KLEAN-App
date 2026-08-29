import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

enum ButtonType { primary, secondary, text }

class AppButton extends StatelessWidget {
  final String text;

  /// Null disables the button, per the Flutter convention. [isLoading] also
  /// disables it, so a request in flight cannot be fired twice.
  final VoidCallback? onPressed;
  final ButtonType type;
  final Color color;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.color = KleanColors.primary,
    this.isLoading = false,
  });

  VoidCallback? get _handler => isLoading ? null : onPressed;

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

  Widget _child(Color spinnerColor, TextStyle style) {
    if (!isLoading) {
      return Text(text, style: style);
    }
    return SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: spinnerColor),
    );
  }

  Widget _buildPrimary() {
    return ElevatedButton(
      onPressed: _handler,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: KleanColors.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KleanSpacings.radius),
        ),
      ),
      child: _child(KleanColors.textPrimary, KleanTextStyles.body),
    );
  }

  Widget _buildSecondary() {
    return OutlinedButton(
      onPressed: _handler,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: color,
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KleanSpacings.radius),
        ),
      ),
      child: _child(color, KleanTextStyles.body),
    );
  }

  Widget _buildTextBtn() {
    return TextButton(
      onPressed: _handler,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero, // looks like normal text
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: _child(color, KleanTextStyles.label.copyWith(color: color)),
    );
  }
}
