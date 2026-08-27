import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:image_picker/image_picker.dart';
import 'package:klean_app/data/repository/auth_repository.dart';
import 'package:klean_app/models/user.dart';
import 'package:klean_app/models/user_profile.dart';

class ProfileViewModel extends ChangeNotifier {
  final ImagePicker _picker;
  final auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final AuthRepository _authRepository;

  ProfileViewModel({
    ImagePicker? picker,
    auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    AuthRepository? authRepository,
  }) : _picker = picker ?? ImagePicker(),
       _firebaseAuth = firebaseAuth ?? auth.FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _authRepository = authRepository ?? AuthRepository() {
    loadProfile();
  }

  static const List<AccountProvider> _supportedProviders = [
    AccountProvider(type: AccountProviderType.google, id: 'google.com'),
    AccountProvider(type: AccountProviderType.facebook, id: 'facebook.com'),
  ];

  User _user = const User(name: 'User', email: '', password: '');

  List<AccountBinding> _accountBindings = const [
    AccountBinding(
      provider: AccountProvider(
        type: AccountProviderType.google,
        id: 'google.com',
      ),
      linkedValue: null,
    ),
    AccountBinding(
      provider: AccountProvider(
        type: AccountProviderType.facebook,
        id: 'facebook.com',
      ),
      linkedValue: null,
    ),
  ];

  bool _isLoading = true;
  bool _isSavingAvatar = false;
  String? _errorMessage;

  User get user => _user;
  List<AccountBinding> get accountBindings => _accountBindings;
  bool get isLoading => _isLoading;
  bool get isSavingAvatar => _isSavingAvatar;
  String? get errorMessage => _errorMessage;

  /// Local file path of the picked image (null = use network avatarUrl)
  String? localAvatarPath;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) {
        _user = const User(name: 'Guest', email: '', password: '');
        _accountBindings = _emptyBindings();
        return;
      }

      final userData = await _readUserDocument(firebaseUser.uid);
      final resolvedName = await _resolveDisplayName(firebaseUser, userData);
      final resolvedEmail =
          _firstNonEmpty([
            userData?['email']?.toString(),
            firebaseUser.email,
          ]) ??
          '';
      final resolvedPhone = _firstNonEmpty([
        userData?['phone_num']?.toString(),
        userData?['phone']?.toString(),
        firebaseUser.phoneNumber,
      ]);
      final resolvedAvatarUrl = _firstNonEmpty([
        firebaseUser.photoURL,
        userData?['avatar_url']?.toString(),
        userData?['avatarUrl']?.toString(),
        userData?['profile_image']?.toString(),
        userData?['profileImage']?.toString(),
        userData?['photo_url']?.toString(),
        userData?['photoUrl']?.toString(),
        userData?['image_url']?.toString(),
        userData?['image']?.toString(),
      ]);

      _user = User(
        name: resolvedName,
        email: resolvedEmail,
        password: '',
        phone: resolvedPhone,
        avatarUrl: resolvedAvatarUrl,
      );
      _accountBindings = _buildBindings(firebaseUser);
    } catch (e, st) {
      AppLog.w('failed to load profile', e, st);
      _errorMessage = 'Failed to load user profile.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> pickAvatar(ImageSource source) async {
    _errorMessage = null;

    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 512,
    );
    if (file == null) {
      return false;
    }

    localAvatarPath = file.path;
    _isSavingAvatar = true;
    notifyListeners();

    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) {
        throw Exception('No authenticated user found.');
      }

      final imageUrl = await _uploadAvatarImage(
        uid: firebaseUser.uid,
        imagePath: file.path,
      );

      await firebaseUser.updatePhotoURL(imageUrl);
      await firebaseUser.reload();

      await _firestore.collection('users').doc(firebaseUser.uid).set({
        'avatar_url': imageUrl,
        'avatarUrl': imageUrl,
        'photo_url': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
        'providerIds': firebaseUser.providerData
            .map((e) => e.providerId)
            .toList(),
      }, SetOptions(merge: true));

      _user = User(
        userId: _user.userId,
        name: _user.name,
        email: _user.email,
        password: _user.password,
        phone: _user.phone,
        avatarUrl: imageUrl,
        roleId: _user.roleId,
      );

      localAvatarPath = null;
      _errorMessage = null;
      return true;
    } on FirebaseException catch (error) {
      localAvatarPath = null;
      _errorMessage = _mapAvatarSaveError(error);
      return false;
    } catch (e, st) {
      AppLog.w('avatar upload failed', e, st);
      localAvatarPath = null;
      _errorMessage =
          'We could not update your profile photo right now. Please try again.';
      return false;
    } finally {
      _isSavingAvatar = false;
      notifyListeners();
    }
  }

  Future<void> logout() {
    return _authRepository.logout();
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      _errorMessage = 'No authenticated user found.';
      notifyListeners();
      return;
    }

    final nextName = name?.trim();
    final nextPhone = phone?.trim();

    try {
      final payload = <String, dynamic>{
        'providerIds': firebaseUser.providerData
            .map((e) => e.providerId)
            .toList(),
      };

      if (nextName != null && nextName.isNotEmpty) {
        payload['username'] = nextName;
        await firebaseUser.updateDisplayName(nextName);
      }

      if (nextPhone != null) {
        payload['phone_num'] = nextPhone;
      }

      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(payload, SetOptions(merge: true));

      _user = User(
        userId: _user.userId,
        name: nextName ?? _user.name,
        email: _user.email,
        password: _user.password,
        phone: nextPhone ?? _user.phone,
        avatarUrl: _user.avatarUrl,
        roleId: _user.roleId,
      );

      _errorMessage = null;
      notifyListeners();
    } catch (e, st) {
      AppLog.w('failed to update profile', e, st);
      _errorMessage = 'Failed to update profile.';
      notifyListeners();
    }
  }

  Future<void> linkProvider(AccountProvider provider) async {
    _errorMessage = null;
    notifyListeners();

    try {
      switch (provider.type) {
        case AccountProviderType.google:
          await _authRepository.linkGoogleProvider();
          break;
        case AccountProviderType.facebook:
          await _authRepository.linkFacebookProvider();
          break;
        case AccountProviderType.unknown:
          throw Exception('Unsupported provider: ${provider.id}');
      }

      await loadProfile();
    } catch (error) {
      _errorMessage = _mapProviderLinkError(error, provider);
      notifyListeners();
    }
  }

  List<AccountBinding> _emptyBindings() {
    return _supportedProviders
        .map(
          (provider) => AccountBinding(provider: provider, linkedValue: null),
        )
        .toList(growable: false);
  }

  List<AccountBinding> _buildBindings(auth.User firebaseUser) {
    final providersById = <String, auth.UserInfo>{};

    for (final info in firebaseUser.providerData) {
      providersById[info.providerId.toLowerCase()] = info;
    }

    return _supportedProviders
        .map((provider) {
          final info = providersById[provider.id.toLowerCase()];
          final linkedValue = info == null
              ? null
              : _firstNonEmpty([
                  info.email,
                  info.displayName,
                  info.phoneNumber,
                  info.uid,
                ]);

          return AccountBinding(provider: provider, linkedValue: linkedValue);
        })
        .toList(growable: false);
  }

  Future<Map<String, dynamic>?> _readUserDocument(String uid) async {
    try {
      final snap = await _firestore.collection('users').doc(uid).get();
      return snap.data();
    } on FirebaseException catch (e) {
      AppLog.w('could not read user document', e);
      return null;
    }
  }

  Future<String> _resolveDisplayName(
    auth.User firebaseUser,
    Map<String, dynamic>? userData,
  ) async {
    final fromAuthService = (await _authRepository.currentUserName()).trim();
    if (fromAuthService.isNotEmpty && fromAuthService != 'Guest') {
      return fromAuthService;
    }

    return _firstNonEmpty([
          userData?['username']?.toString(),
          userData?['userName']?.toString(),
          userData?['name']?.toString(),
          firebaseUser.displayName,
          firebaseUser.email?.split('@').first,
        ]) ??
        'User';
  }

  String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }

  String _mapProviderLinkError(Object error, AccountProvider provider) {
    final errorText = error.toString();

    if (errorText.contains('provider-already-linked')) {
      return '${provider.label} is already linked.';
    }
    if (errorText.contains('credential-already-in-use')) {
      return '${provider.label} is linked to another account.';
    }
    if (errorText.contains('cancelled')) {
      return '${provider.label} linking was cancelled.';
    }

    return errorText.replaceFirst('Exception: ', '');
  }

  String _mapAvatarSaveError(FirebaseException error) {
    switch (error.code) {
      case 'unauthorized':
        return 'We could not update your profile photo right now. Please try again later.';
      case 'bucket-not-found':
        return 'Photo upload is temporarily unavailable. Please try again later.';
      case 'project-not-found':
        return 'Photo upload is temporarily unavailable. Please try again later.';
      case 'quota-exceeded':
        return 'Photo upload is busy right now. Please try again in a few minutes.';
      case 'retry-limit-exceeded':
        return 'Network issue while uploading your photo. Please check your connection and try again.';
      case 'canceled':
        return 'Photo update was cancelled.';
      default:
        return 'We could not update your profile photo right now. Please try again.';
    }
  }

  Future<String> _uploadAvatarImage({
    required String uid,
    required String imagePath,
  }) async {
    final storageRef = _storage
        .ref()
        .child('users')
        .child(uid)
        .child('profile')
        .child('avatar.jpg');

    final metadata = SettableMetadata(contentType: 'image/jpeg');
    await storageRef.putFile(File(imagePath), metadata);
    return storageRef.getDownloadURL();
  }
}
