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

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Stream<User?> get userChanges => _auth.userChanges();

  Future<void> _ensureGoogleInitialized() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }
  }

  /// Sign Up: Creates account with Name, Email & Password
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

  /// Sign Up Helper: Fetches Name & Email from Google without querying Firestore before login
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

  /// Login with Email & Password
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Login with Google: Authenticates first, then verifies user exists in Firestore
  Future<UserCredential> loginWithGoogle() async {
    await _ensureGoogleInitialized();

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();

    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    // Pehle Firebase Auth mein sign in karein taake request.auth valid ho jaye
    final UserCredential userCredential = await _auth.signInWithCredential(
      credential,
    );

    final User? user = userCredential.user;
    if (user == null) {
      throw Exception('Google authentication failed.');
    }

    // Ab authenticated user ke sath apni Firestore profile document check karein
    final docSnap = await _firestore.collection('users').doc(user.uid).get();

    if (!docSnap.exists) {
      // Agar pehle Sign Up nahi kiya tha to naya auth record delete karke Sign Up ka kahein
      try {
        await user.delete();
      } catch (_) {
        await _auth.signOut();
      }
      await GoogleSignIn.instance.signOut();
      throw Exception(
        'Account not found for ${googleUser.email}. Please Sign Up first and set a password.',
      );
    }

    return userCredential;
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
