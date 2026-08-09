import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'security_service.dart';

/// AuthService encapsulates Firebase Authentication with demo fallback capabilities.
class AuthService {
  fb.FirebaseAuth? _firebaseAuth;

  AuthService() {
    try {
      _firebaseAuth = fb.FirebaseAuth.instance;
    } catch (e) {
      debugPrint('Firebase Auth not initialized: $e. Running in demo mode.');
    }
  }

  /// Current Firebase User or Null
  fb.User? get currentFbUser => _firebaseAuth?.currentUser;

  /// Stream of Auth State changes
  Stream<fb.User?> get authStateChanges {
    if (_firebaseAuth != null) {
      return _firebaseAuth!.authStateChanges();
    }
    return Stream.value(null);
  }

  /// Sign Up with Email & Password
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
    required String phone,
    required String pin,
  }) async {
    final pinHash = SecurityService.hashPin(pin);
    final walletId = 'WAL-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    if (_firebaseAuth != null) {
      try {
        final credential = await _firebaseAuth!.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await credential.user?.updateDisplayName(displayName);

        return UserModel(
          uid: credential.user!.uid,
          email: email.trim(),
          displayName: displayName.trim(),
          phone: phone.trim(),
          walletBalance: 500.0, // Welcome signup bonus
          currency: 'USD',
          walletId: walletId,
          securityPinHash: pinHash,
          createdAt: DateTime.now(),
          avatarUrl: 'https://i.pravatar.cc/150?u=${credential.user!.uid}',
        );
      } catch (e) {
        debugPrint('Firebase Sign Up error: $e. Fallback to demo mode.');
      }
    }

    // Demo Mode fallback user creation
    return UserModel(
      uid: 'DEMO_USER_${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim(),
      displayName: displayName.trim(),
      phone: phone.trim(),
      walletBalance: 1250.0,
      currency: 'USD',
      walletId: walletId,
      securityPinHash: pinHash,
      createdAt: DateTime.now(),
      avatarUrl: 'https://i.pravatar.cc/150?u=demo_user',
    );
  }

  /// Sign In with Email & Password
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (_firebaseAuth != null) {
      try {
        await _firebaseAuth!.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return null; // Success
      } on fb.FirebaseAuthException catch (e) {
        return e.message ?? 'Authentication failed';
      } catch (e) {
        return 'An unexpected error occurred';
      }
    }
    return null; // Demo success
  }

  /// Sign Out
  Future<void> signOut() async {
    if (_firebaseAuth != null) {
      await _firebaseAuth!.signOut();
    }
  }
}
