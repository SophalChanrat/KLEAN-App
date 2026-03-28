import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Auth {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static Future<void>? _googleInitFuture;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> _findUsernameByEmail(String email) async {
    try {
      final byEmailSnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(5)
          .get();

      for (final doc in byEmailSnapshot.docs) {
        final username = _readUsernameFromData(doc.data());
        if (username != null) {
          return username;
        }
      }
    } catch (_) {
      // Keep fallback behavior resilient when query/index/rules fail.
    }

    return null;
  }

  Future<String?> _findUsernameByUidField(String uid) async {
    try {
      final byUidSnapshot = await _firestore
          .collection('users')
          .where('uid', isEqualTo: uid)
          .limit(5)
          .get();

      for (final doc in byUidSnapshot.docs) {
        final username = _readUsernameFromData(doc.data());
        if (username != null) {
          return username;
        }
      }
    } catch (_) {
      // Keep fallback behavior resilient when query/index/rules fail.
    }

    return null;
  }

  String? _readUsernameFromData(Map<String, dynamic>? data) {
    if (data == null) {
      return null;
    }

    final candidates = <String?>[
      data['username'] as String?,
      data['userName'] as String?,
      data['full_name'] as String?,
      data['fullname'] as String?,
      data['name'] as String?,
    ];

    for (final value in candidates) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }

    return null;
  }

  Future<String> getCurrentUserName() async {
    final user = _auth.currentUser;
    if (user == null) {
      return 'Guest';
    }

    final email = (user.email ?? '').trim();
    if (email.isNotEmpty) {
      final usernameFromEmail = await _findUsernameByEmail(email);
      if (usernameFromEmail != null) {
        return usernameFromEmail;
      }

      final normalizedEmail = email.toLowerCase();
      if (normalizedEmail != email) {
        final usernameFromNormalizedEmail = await _findUsernameByEmail(
          normalizedEmail,
        );
        if (usernameFromNormalizedEmail != null) {
          return usernameFromNormalizedEmail;
        }
      }
    }

    final usernameFromUidField = await _findUsernameByUidField(user.uid);
    if (usernameFromUidField != null) {
      return usernameFromUidField;
    }

    try {
      final uidDoc = await _firestore.collection('users').doc(user.uid).get();
      final usernameFromUidDoc = _readUsernameFromData(uidDoc.data());
      if (usernameFromUidDoc != null) {
        return usernameFromUidDoc;
      }
    } catch (_) {
      // Keep fallback behavior resilient when read/rules fail.
    }

    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }

    if (email.contains('@')) {
      return email.split('@').first;
    }

    return 'User';
  }

  Future<String?> getCurrentUserAvatarUrl() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }

    final authPhoto = user.photoURL?.trim();
    if (authPhoto != null && authPhoto.isNotEmpty) {
      return authPhoto;
    }

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final data = userDoc.data();
      if (data == null) {
        return null;
      }

      final candidates = <String?>[
        data['avatar_url']?.toString(),
        data['avatarUrl']?.toString(),
        data['profile_image']?.toString(),
        data['profileImage']?.toString(),
        data['photo_url']?.toString(),
        data['photoUrl']?.toString(),
        data['image_url']?.toString(),
        data['image']?.toString(),
      ];

      for (final value in candidates) {
        final trimmed = value?.trim();
        if (trimmed != null && trimmed.isNotEmpty) {
          return trimmed;
        }
      }
    } catch (_) {
      // Keep fallback behavior resilient when read/rules fail.
    }

    return null;
  }

  Future<void> _upsertUserProfile(
    User user, {
    String? username,
    String? phoneNumber,
  }) async {
    final normalizedUsername = (username ?? user.displayName)?.trim();
    final normalizedPhone = (phoneNumber ?? user.phoneNumber)?.trim();

    final payload = <String, dynamic>{
      'uid': user.uid,
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
      'providerIds': user.providerData.map((e) => e.providerId).toList(),
      'phone': FieldValue.delete(),
    };

    if (normalizedUsername != null && normalizedUsername.isNotEmpty) {
      payload['username'] = normalizedUsername;
    }

    if (normalizedPhone != null && normalizedPhone.isNotEmpty) {
      payload['phone_num'] = normalizedPhone;
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(payload, SetOptions(merge: true));
  }

  Future<void> _ensureGoogleInitialized() {
    final serverClientId = dotenv.env['GOOGLE_SERVER_CLIENT_ID'];

    return _googleInitFuture ??= GoogleSignIn.instance.initialize(
      serverClientId: (serverClientId == null || serverClientId.isEmpty)
          ? null
          : serverClientId,
    );
  }

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      return;
    }

    if (!user.emailVerified) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'email-not-verified',
        message: 'Please verify your email first.',
      );
    }

    await _upsertUserProfile(user);
  }

  Future<void> signUpWithEmailAndPassword(
    String email,
    String password, {
    String? username,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      return;
    }

    await _upsertUserProfile(
      user,
      username: username?.trim().isEmpty ?? true ? null : username!.trim(),
    );

    await user.sendEmailVerification();
  }

  Future<void> resendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No active user found to verify email.');
    }

    await user.sendEmailVerification();
  }

  Future<bool> refreshAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) {
      return false;
    }

    await user.reload();
    final refreshedUser = _auth.currentUser;
    return refreshedUser?.emailVerified ?? false;
  }

  Future<void> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;

    if (googleAuth.idToken == null) {
      throw Exception('Google ID token is missing.');
    }

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;

    if (user == null) {
      throw Exception('Unable to complete Google sign-in.');
    }

    await _upsertUserProfile(user, username: user.displayName);
  }

  Future<void> signInWithFacebook() async {
    final result = await FacebookAuth.instance.login(
      permissions: ['email', 'public_profile'],
    );

    switch (result.status) {
      case LoginStatus.success:
        final token = result.accessToken;
        if (token == null) {
          throw Exception('Facebook access token is missing.');
        }

        final credential = FacebookAuthProvider.credential(token.tokenString);
        final userCredential = await _auth.signInWithCredential(credential);
        final user = userCredential.user;

        if (user == null) {
          throw Exception('Unable to complete Facebook sign-in.');
        }

        final userData = await FacebookAuth.instance.getUserData(
          fields: 'name,email,picture.width(200)',
        );

        await _upsertUserProfile(
          user,
          username: (userData['name'] as String?) ?? user.displayName,
        );
        return;
      case LoginStatus.cancelled:
        throw Exception('Facebook sign-in was cancelled.');
      case LoginStatus.failed:
        throw Exception(result.message ?? 'Facebook sign-in failed.');
      case LoginStatus.operationInProgress:
        throw Exception('Facebook sign-in is already in progress.');
    }
  }

  Future<void> linkWithGoogle() async {
    await _ensureGoogleInitialized();

    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user to link Google.');
    }

    final alreadyLinked = user.providerData.any(
      (info) => info.providerId.toLowerCase() == 'google.com',
    );
    if (alreadyLinked) {
      return;
    }

    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;

    if (googleAuth.idToken == null) {
      throw Exception('Google ID token is missing.');
    }

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    await user.linkWithCredential(credential);
    await user.reload();

    final refreshedUser = _auth.currentUser;
    if (refreshedUser == null) {
      throw Exception('Unable to refresh user after linking Google.');
    }

    await _upsertUserProfile(
      refreshedUser,
      username: refreshedUser.displayName,
      phoneNumber: refreshedUser.phoneNumber,
    );
  }

  Future<void> linkWithFacebook() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user to link Facebook.');
    }

    final alreadyLinked = user.providerData.any(
      (info) => info.providerId.toLowerCase() == 'facebook.com',
    );
    if (alreadyLinked) {
      return;
    }

    final result = await FacebookAuth.instance.login(
      permissions: ['email', 'public_profile'],
    );

    switch (result.status) {
      case LoginStatus.success:
        final token = result.accessToken;
        if (token == null) {
          throw Exception('Facebook access token is missing.');
        }

        final credential = FacebookAuthProvider.credential(token.tokenString);
        await user.linkWithCredential(credential);
        await user.reload();

        final refreshedUser = _auth.currentUser;
        if (refreshedUser == null) {
          throw Exception('Unable to refresh user after linking Facebook.');
        }

        final userData = await FacebookAuth.instance.getUserData(
          fields: 'name,email,picture.width(200)',
        );

        await _upsertUserProfile(
          refreshedUser,
          username: (userData['name'] as String?) ?? refreshedUser.displayName,
          phoneNumber: refreshedUser.phoneNumber,
        );
        return;
      case LoginStatus.cancelled:
        throw Exception('Facebook linking was cancelled.');
      case LoginStatus.failed:
        throw Exception(result.message ?? 'Facebook linking failed.');
      case LoginStatus.operationInProgress:
        throw Exception('Facebook linking is already in progress.');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
