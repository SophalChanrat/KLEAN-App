import 'package:flutter/material.dart';
import 'package:klean_app/services/auth.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/theme/theme.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  static final Auth _auth = Auth();

  void _handleLogout(BuildContext context) {
    _auth.signOut();
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (ctx) => Login()));
  }

  String _greetingForName(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty || normalized == 'Guest') {
      return 'Let\'s order food!';
    }

    final parts = normalized.split(RegExp(r'\s+'));
    final trimmed = parts.length > 1 ? parts.last : parts.first;
    if (trimmed.isEmpty || trimmed == 'Guest') {
      return 'Let\'s order food!';
    }
    return 'Let\'s order food, $trimmed!';
  }

  ImageProvider<Object>? _avatarProvider(String? url) {
    final normalized = url?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    if (normalized.startsWith('http')) {
      return NetworkImage(normalized);
    }

    return AssetImage(normalized);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            FutureBuilder<String?>(
              future: _auth.getCurrentUserAvatarUrl(),
              builder: (context, snapshot) {
                final imageProvider = _avatarProvider(snapshot.data);
                return CircleAvatar(
                  backgroundColor: KleanColors.textWhite,
                  backgroundImage: imageProvider,
                  child: imageProvider == null
                      ? Icon(Icons.person, color: KleanColors.textPrimary)
                      : null,
                );
              },
            ),
            const SizedBox(width: 10),
            FutureBuilder<String>(
              future: _auth.getCurrentUserName(),
              builder: (context, snapshot) {
                final greeting = _greetingForName(snapshot.data ?? '');
                return Text(greeting, style: KleanTextStyles.body);
              },
            ),
          ],
        ),
        Icon(Icons.notifications, color: KleanColors.textPrimary),

        // Only for testing, should be removed in production
        IconButton(
          icon: Icon(Icons.logout),
          color: KleanColors.textPrimary,
          onPressed: () {
            _handleLogout(context);
          },
        ),
      ],
    );
  }
}
