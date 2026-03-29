import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:klean_app/models/user_profile.dart';
import 'package:klean_app/ui/screens/profile/viewmodels/profile_viewmodel.dart';
import 'package:klean_app/ui/screens/profile/widgets/account_binding_tile.dart';
import 'package:klean_app/ui/screens/profile/widgets/profile_header.dart';
import 'package:klean_app/ui/screens/profile/widgets/profile_info_tile.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/display/nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final int _navIndex = 4; // profile tab active

  static const List<NavBarItem> _navItems = [
    NavBarItem(icon: Icons.home, label: 'Home'),
    NavBarItem(icon: Icons.search, label: 'Search'),
    NavBarItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
    NavBarItem(icon: Icons.favorite_border, label: 'Favourite'),
    NavBarItem(icon: Icons.person, label: 'Profile'),
  ];

  void _showEditSheet(
    BuildContext context,
    ProfileViewModel vm, {
    required String label,
    required String currentValue,
    required Future<void> Function(String) onSave,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final controller = TextEditingController(text: currentValue);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: KleanSpacings.l,
          right: KleanSpacings.l,
          top: KleanSpacings.l,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + KleanSpacings.l,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit $label',
              style: KleanTextStyles.body.copyWith(
                fontWeight: FontWeight.bold,
                color: KleanColors.textPrimary,
              ),
            ),
            const SizedBox(height: KleanSpacings.m),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KleanSpacings.radius),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KleanSpacings.radius),
                  borderSide: const BorderSide(
                    color: KleanColors.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: KleanSpacings.m),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Save',
                onPressed: () async {
                  final value = controller.text.trim();
                  if (value.isNotEmpty) {
                    await onSave(value);
                  }
                  if (!ctx.mounted) {
                    return;
                  }
                  Navigator.pop(ctx);

                  final error = vm.errorMessage;
                  if (error != null && context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error)));
                  }
                },
                type: ButtonType.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPickerSheet(BuildContext context, ProfileViewModel vm) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () async {
                Navigator.pop(context);
                final saved = await vm.pickAvatar(ImageSource.camera);
                if (!context.mounted) {
                  return;
                }

                final error = vm.errorMessage;
                if (error != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error)));
                  return;
                }

                if (saved) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile image updated.')),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () async {
                Navigator.pop(context);
                final saved = await vm.pickAvatar(ImageSource.gallery);
                if (!context.mounted) {
                  return;
                }

                final error = vm.errorMessage;
                if (error != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error)));
                  return;
                }

                if (saved) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile image updated.')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleProviderTileTap(
    BuildContext context,
    ProfileViewModel vm,
    AccountBinding binding,
  ) async {
    if (binding.isLinked) {
      return;
    }

    await vm.linkProvider(binding.provider);

    if (!context.mounted) {
      return;
    }

    final error = vm.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${binding.provider.label} linked successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(),
      child: Consumer<ProfileViewModel>(
        builder: (context, vm, _) {
          final user = vm.user;
          return Scaffold(
            backgroundColor: Colors.white,
            body: Column(
              children: [
                // ── Yellow Header ────────────────────────────────────────
                ProfileHeader(
                  name: user.name,
                  avatarUrl: user.avatarUrl,
                  localAvatarPath: vm.localAvatarPath,
                  isSavingAvatar: vm.isSavingAvatar,
                  onCameraPressed: () => _showPickerSheet(context, vm),
                ),

                // ── Scrollable content ───────────────────────────────────
                Expanded(
                  child: vm.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            vertical: KleanSpacings.m,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (vm.errorMessage != null)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: KleanSpacings.m,
                                  ),
                                  child: Text(
                                    vm.errorMessage!,
                                    style: KleanTextStyles.label.copyWith(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                              if (vm.errorMessage != null)
                                const SizedBox(height: KleanSpacings.s),

                              // ── Profile Info ───────────────────────────────
                              ProfileInfoTile(
                                label: 'Name',
                                value: user.name,
                                onTap: () => _showEditSheet(
                                  context,
                                  vm,
                                  label: 'Name',
                                  currentValue: user.name,
                                  onSave: (v) => vm.updateProfile(name: v),
                                ),
                              ),
                              ProfileInfoTile(
                                label: 'Email',
                                value: user.email.isEmpty ? null : user.email,
                              ),
                              ProfileInfoTile(
                                label: 'Phone Number',
                                value: user.phone,
                                onTap: () => _showEditSheet(
                                  context,
                                  vm,
                                  label: 'Phone Number',
                                  currentValue: user.phone ?? '',
                                  keyboardType: TextInputType.phone,
                                  onSave: (v) => vm.updateProfile(phone: v),
                                ),
                              ),

                              const SizedBox(height: KleanSpacings.l),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: KleanSpacings.m,
                                ),
                                child: Text(
                                  'Personalization',
                                  style: KleanTextStyles.body.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: KleanColors.textPrimary,
                                  ),
                                ),
                              ),
                              ProfileInfoTile(
                                label: 'Dining Preferences',
                                value: 'Cuisines, vibe, budget, and features',
                                onTap: () {
                                  context.push(
                                    AppRouter.userPreferences,
                                    extra: true,
                                  );
                                },
                              ),

                              const SizedBox(height: KleanSpacings.l),

                              // ── Account Binding ────────────────────────────
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: KleanSpacings.m,
                                ),
                                child: Text(
                                  'Account Binding',
                                  style: KleanTextStyles.body.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: KleanColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: KleanSpacings.s),
                              ...vm.accountBindings.map(
                                (b) => AccountBindingTile(
                                  provider: b.provider,
                                  linkedValue: b.linkedValue,
                                  onTap: b.isLinked
                                      ? null
                                      : () => _handleProviderTileTap(
                                          context,
                                          vm,
                                          b,
                                        ),
                                ),
                              ),

                              const SizedBox(height: KleanSpacings.xl),

                              // ── Log out ────────────────────────────────────
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: KleanSpacings.l,
                                ),
                                child: AppButton(
                                  text: 'Log out',
                                  onPressed: () async {
                                    try {
                                      await vm.logout();
                                      if (!context.mounted) {
                                        return;
                                      }
                                      context.go(AppRouter.login);
                                    } catch (_) {
                                      if (!context.mounted) {
                                        return;
                                      }
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Failed to log out'),
                                        ),
                                      );
                                    }
                                  },
                                  type: ButtonType.secondary,
                                  color: Colors.redAccent,
                                ),
                              ),

                              const SizedBox(height: KleanSpacings.l),
                            ],
                          ),
                        ),
                ),

                // ── Bottom Nav Bar ───────────────────────────────────────
                SafeArea(
                  top: false,
                  child: KleanNavBar(
                    items: _navItems,
                    currentIndex: _navIndex,
                    onTap: (index) {
                      context.go(AppRouter.routeForBottomTab(index));
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
