import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleProfileData {
  final String name;
  final String email;

  const GoogleProfileData({required this.name, required this.email});
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static bool _googleInitialized = false;

  static final StreamController<bool> _verifyingController =
      StreamController<bool>.broadcast();
  static bool _isVerifyingLogin = false;

  // Rebuild hone par bhi error message mehfooz rakhne ke liye
  static String? pendingLoginPopupError;

  static bool get isVerifyingLogin => _isVerifyingLogin;
  static Stream<bool> get verifyingStream => _verifyingController.stream;

  static void _setVerifying(bool value) {
    _isVerifyingLogin = value;
    _verifyingController.add(value);
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Stream<User?> get userChanges => _auth.userChanges();

  Future<void> _ensureGoogleInitialized() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }
  }

  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw Exception('Account creation failed.');
    }

    await user.updateDisplayName(name.trim());
    await user.reload();

    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'role': 'citizen',
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return credential;
  }

  Future<GoogleProfileData> fetchGoogleAccountForSignUp() async {
    await _ensureGoogleInitialized();

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();

    return GoogleProfileData(
      name: googleUser.displayName?.trim() ?? '',
      email: googleUser.email.trim().toLowerCase(),
    );
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> loginWithGoogle() async {
    await _ensureGoogleInitialized();
    pendingLoginPopupError = null;

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();

    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    _setVerifying(true);
    try {
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      final User? user = userCredential.user;
      if (user == null) {
        throw Exception('Google authentication failed.');
      }

      final docSnap = await _firestore.collection('users').doc(user.uid).get();

      if (!docSnap.exists) {
        const msgPrefix = 'No account is registered with ';
        final errMsg =
            '$msgPrefix${googleUser.email}. Please Sign Up first and set a password.';
        pendingLoginPopupError = errMsg;

        try {
          await user.delete();
        } catch (_) {
          await _auth.signOut();
        }
        await GoogleSignIn.instance.signOut();
        throw Exception(errMsg);
      }

      return userCredential;
    } finally {
      _setVerifying(false);
    }
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final document = await _firestore.collection('users').doc(user.uid).get();
    return document.data();
  }

  Future<void> forgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}
