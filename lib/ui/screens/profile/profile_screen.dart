import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  int _navIndex = 4; // profile tab active

  static const List<NavBarItem> _navItems = [
    NavBarItem(icon: Icons.home_outlined, label: 'Home'),
    NavBarItem(icon: Icons.search, label: 'Search'),
    NavBarItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
    NavBarItem(icon: Icons.calendar_month_outlined, label: 'Bookings'),
    NavBarItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  void _showEditSheet(
    BuildContext context,
    ProfileViewModel vm, {
    required String label,
    required String currentValue,
    required void Function(String) onSave,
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
                onPressed: () {
                  final value = controller.text.trim();
                  if (value.isNotEmpty) onSave(value);
                  Navigator.pop(ctx);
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
              onTap: () {
                Navigator.pop(context);
                vm.pickAvatar(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                vm.pickAvatar(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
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
            body: SafeArea(
              child: Column(
                children: [
                  // ── Yellow Header ────────────────────────────────────────
                  ProfileHeader(
                    name: user.name,
                    avatarUrl: user.avatarUrl,
                    localAvatarPath: vm.localAvatarPath,
                    onCameraPressed: () => _showPickerSheet(context, vm),
                  ),

                  // ── Scrollable content ───────────────────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        vertical: KleanSpacings.m,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                            value: user.email,
                            onTap: () => _showEditSheet(
                              context,
                              vm,
                              label: 'Email',
                              currentValue: user.email,
                              keyboardType: TextInputType.emailAddress,
                              onSave: (v) => vm.updateProfile(email: v),
                            ),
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
                          ProfileInfoTile(label: 'Favorite'),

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
                              onPressed: vm.logout,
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
                  KleanNavBar(
                    items: _navItems,
                    currentIndex: _navIndex,
                    onTap: (index) {
                      context.go(AppRouter.routeForBottomTab(index));
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
