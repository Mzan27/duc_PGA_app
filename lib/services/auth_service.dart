import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _googleSignInInitialized = false;

  AuthService() {
    _initGoogleSignInIfNeeded();
  }

  Future<void> _initGoogleSignInIfNeeded() async {
    if (!kIsWeb && !_googleSignInInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleSignInInitialized = true;
    }
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> signInWithGoogle() async {
    final UserCredential credential;

    if (kIsWeb) {
      final GoogleAuthProvider authProvider = GoogleAuthProvider();
      credential = await _auth.signInWithPopup(authProvider);
    } else {
      await _initGoogleSignInIfNeeded();
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential oauthCredential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      credential = await _auth.signInWithCredential(oauthCredential);
    }

    final user = credential.user;
    if (user != null) {
      await _upsertUserProfile(user);
    }
    return credential;
  }

  Future<void> _upsertUserProfile(User user) async {
    final userRef = _db.collection('users').doc(user.uid);
    final snapshot = await userRef.get();

    final rawName = (user.displayName ?? '').trim();
    final safeName = rawName.isEmpty
        ? 'User'
        : (rawName.length > 100 ? rawName.substring(0, 100) : rawName);

    final email = user.email?.trim();
    final photoUrl = user.photoURL?.trim();

    if (!snapshot.exists) {
      final data = <String, dynamic>{
        'uid': user.uid,
        'displayName': safeName,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (email != null && email.isNotEmpty && email.length <= 320) {
        data['email'] = email;
      }
      if (photoUrl != null &&
          photoUrl.length <= 2048 &&
          (photoUrl.startsWith('https://') || photoUrl.startsWith('http://'))) {
        data['photoUrl'] = photoUrl;
      }
      await userRef.set(data);
    } else {
      final updates = <String, dynamic>{
        'displayName': safeName,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (email != null && email.isNotEmpty && email.length <= 320) {
        updates['email'] = email;
      }
      if (photoUrl != null &&
          photoUrl.length <= 2048 &&
          (photoUrl.startsWith('https://') || photoUrl.startsWith('http://'))) {
        updates['photoUrl'] = photoUrl;
      }
      await userRef.update(updates);
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      await _initGoogleSignInIfNeeded();
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }
}

