class AccountBinding {
  final String provider; // 'google', 'telegram', 'facebook', 'apple'
  final String? linkedValue; // email/username if linked, null if not

  const AccountBinding({required this.provider, this.linkedValue});

  bool get isLinked => linkedValue != null;
}
