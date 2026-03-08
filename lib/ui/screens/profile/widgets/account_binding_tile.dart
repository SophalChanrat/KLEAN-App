import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/ui/theme/theme.dart';

class AccountBindingTile extends StatelessWidget {
  final String provider;
  final String? linkedValue;
  final VoidCallback? onTap;

  const AccountBindingTile({
    super.key,
    required this.provider,
    this.linkedValue,
    this.onTap,
  });

  Widget _providerIcon() {
    switch (provider.toLowerCase()) {
      case 'google':
        return Image.network(
          'https://www.google.com/favicon.ico',
          width: 24,
          height: 24,
          errorBuilder: (_, __, ___) =>
              const Icon(FontAwesomeIcons.google, size: 24),
        );
      case 'telegram':
        return const Icon(FontAwesomeIcons.telegram, size: 24, color: Color(0xFF2AABEE));
      case 'facebook':
        return const Icon(FontAwesomeIcons.facebook, size: 24, color: Color(0xFF1877F2));
      case 'apple':
        return const Icon(FontAwesomeIcons.apple, size: 24, color: Colors.black);
      default:
        return const Icon(FontAwesomeIcons.link, size: 24);
    }
  }

  String get _providerLabel =>
      provider[0].toUpperCase() + provider.substring(1);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: KleanSpacings.m),
          leading: _providerIcon(),
          title: Text(
            _providerLabel,
            style: KleanTextStyles.body
                .copyWith(color: KleanColors.textPrimary),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                linkedValue ?? 'Not Linked',
                style: KleanTextStyles.body.copyWith(
                  color: linkedValue != null
                      ? KleanColors.textSecondary
                      : KleanColors.inactive,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right,
                  color: KleanColors.textSecondary, size: 20),
            ],
          ),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: KleanSpacings.m),
      ],
    );
  }
}
