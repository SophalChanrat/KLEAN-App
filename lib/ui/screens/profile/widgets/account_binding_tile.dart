import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/models/user_profile_model.dart';
import 'package:klean_app/ui/theme/theme.dart';

class AccountBindingTile extends StatelessWidget {
  final AccountProvider provider;
  final String? linkedValue;
  final VoidCallback? onTap;

  const AccountBindingTile({
    super.key,
    required this.provider,
    this.linkedValue,
    this.onTap,
  });

  Widget _providerIcon() {
    switch (provider.type) {
      case AccountProviderType.google:
        return Image.network(
          'https://www.google.com/favicon.ico',
          width: 24,
          height: 24,
          errorBuilder: (context, error, stackTrace) =>
              const FaIcon(FontAwesomeIcons.google, size: 24),
        );
      case AccountProviderType.facebook:
        return const FaIcon(
          FontAwesomeIcons.facebook,
          size: 24,
          color: KleanColors.facebookBrand,
        );
      case AccountProviderType.unknown:
        return const FaIcon(FontAwesomeIcons.link, size: 24);
    }
  }

  String get _providerLabel => provider.label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: KleanSpacings.m,
          ),
          leading: _providerIcon(),
          title: Text(
            _providerLabel,
            style: KleanTextStyles.body.copyWith(
              color: KleanColors.textPrimary,
            ),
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
              const Icon(
                Icons.chevron_right,
                color: KleanColors.textSecondary,
                size: 20,
              ),
            ],
          ),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: KleanSpacings.m),
      ],
    );
  }
}
