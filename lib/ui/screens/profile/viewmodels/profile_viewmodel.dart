import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:klean_app/models/user.dart';
import 'package:klean_app/models/user_profile.dart';

class ProfileViewModel extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  // ── Mock data ─────────────────────────────────────────────────────────────
  User _user = const User(
    name: 'Kun Pich',
    email: 'Kunpich@gmail.com',
    password: '',
    phone: '098899889',
    avatarUrl: null,
  );

  List<AccountBinding> _accountBindings = const [
    AccountBinding(provider: 'google',   linkedValue: 'Kunpich@gmail.com'),
    AccountBinding(provider: 'telegram', linkedValue: 'Kunpich'),
    AccountBinding(provider: 'facebook', linkedValue: null),
    AccountBinding(provider: 'apple',    linkedValue: null),
  ];

  User get user => _user;
  List<AccountBinding> get accountBindings => _accountBindings;

  /// Local file path of the picked image (null = use network avatarUrl)
  String? localAvatarPath;

  Future<void> pickAvatar(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 512,
    );
    if (file == null) return;
    localAvatarPath = file.path;
    notifyListeners();
  }

  void logout() {
    // TODO: wire up FirebaseAuth.instance.signOut()
  }

  void updateProfile({String? name, String? email, String? phone}) {
    _user = User(
      userId: _user.userId,
      name: name ?? _user.name,
      email: email ?? _user.email,
      password: _user.password,
      phone: phone ?? _user.phone,
      avatarUrl: _user.avatarUrl,
      roleId: _user.roleId,
    );
    notifyListeners();
  }
}
