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

  Future<String> getCurrentUserName() async {
    final user = _auth.currentUser;
    if (user == null) {
      return 'Guest';
    }

    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final username = (doc.data()?['username'] as String?)?.trim();
    if (username != null && username.isNotEmpty) {
      return username;
    }

    final email = user.email ?? '';
    if (email.contains('@')) {
      return email.split('@').first;
    }

    return 'User';
  }

  Future<void> _upsertUserProfile(
    User user, {
    String? username,
    String? phoneNumber,
  }) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'phone_num': phoneNumber ?? user.phoneNumber ?? '',
      'username': username ?? user.displayName,
      'createdAt': FieldValue.serverTimestamp(),
      'providerIds': user.providerData.map((e) => e.providerId).toList(),
    }, SetOptions(merge: true));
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
    if (user != null) {
      await _upsertUserProfile(user);
    }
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

  Future<void> signOut() async {
    await _auth.signOut();
  }
}