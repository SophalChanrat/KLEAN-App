enum AccountProviderType { google, facebook, unknown }

class AccountProvider {
  final AccountProviderType type;
  final String id;

  const AccountProvider({required this.type, required this.id});

  factory AccountProvider.fromId(String id) {
    switch (id.toLowerCase()) {
      case 'google.com':
        return const AccountProvider(
          type: AccountProviderType.google,
          id: 'google.com',
        );
      case 'facebook.com':
        return const AccountProvider(
          type: AccountProviderType.facebook,
          id: 'facebook.com',
        );
      default:
        return AccountProvider(type: AccountProviderType.unknown, id: id);
    }
  }

  String get label {
    switch (type) {
      case AccountProviderType.google:
        return 'Google';
      case AccountProviderType.facebook:
        return 'Facebook';
      case AccountProviderType.unknown:
        return id;
    }
  }
}

class AccountBinding {
  final AccountProvider provider;
  final String? linkedValue;

  const AccountBinding({required this.provider, this.linkedValue});

  bool get isLinked {
    final value = linkedValue?.trim();
    return value != null && value.isNotEmpty;
  }
}
