import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/theme/theme.dart';

class AddReviewHeader extends StatelessWidget implements PreferredSizeWidget {
  const AddReviewHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: KleanColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.close, color: KleanColors.textPrimary),
      ),
      centerTitle: false,
      titleSpacing: 0,
      title: Text(
        title,
        style: KleanTextStyles.body.copyWith(
          fontWeight: FontWeight.w600,
          color: KleanColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
