import 'package:flutter/material.dart';
import 'package:klean_app/services/auth.dart';
import 'package:klean_app/ui/screens/login_signup/login.dart';
import 'package:klean_app/ui/theme/theme.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  void _handleLogout(BuildContext context) {
    Auth auth = Auth();
    auth.signOut();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (ctx) => Login())
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: KleanColors.textWhite,
              child: Icon(Icons.person, color: KleanColors.textPrimary),
            ),
            const SizedBox(width: 10),
            Text('Let\'s order food, Sok!', style: KleanTextStyles.body),
          ],
        ),
        Icon(Icons.notifications, color: KleanColors.textPrimary),

        // Only for testing, should be removed in production
        IconButton(icon: Icon(Icons.logout), color: KleanColors.textPrimary, onPressed: () {
          _handleLogout(context);
        }),
      ],
    );
  }
}
