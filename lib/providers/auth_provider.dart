import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/security_service.dart';

/// AuthProvider manages user authentication session, profile updates, and PIN verification state.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _initDemoUser();
  }

  /// Initialize default demo user session for immediate offline/preview play
  void _initDemoUser() {
    _currentUser = UserModel(
      uid: 'USR_882910',
      email: 'alex.morgan@paypulse.io',
      displayName: 'Alex Morgan',
      phone: '+1 (555) 234-5678',
      walletBalance: 3450.75,
      currency: 'USD',
      walletId: 'WAL-8829-4019',
      securityPinHash: SecurityService.hashPin('1234'), // Default PIN is 1234
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    );
    notifyListeners();
  }

  /// Update User Balance in Local State
  void updateBalance(double newBalance) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(walletBalance: newBalance);
      notifyListeners();
    }
  }

  /// Sign Up New User
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
    required String phone,
    required String pin,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _authService.signUp(
        email: email,
        password: password,
        displayName: displayName,
        phone: phone,
        pin: pin,
      );

      await _firestoreService.createUserProfile(user);
      _currentUser = user;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Sign In Existing User
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final err = await _authService.signIn(email: email, password: password);
      if (err != null) {
        _errorMessage = err;
        _setLoading(false);
        return false;
      }

      // If Firebase user exists, load profile, else fallback to demo
      if (_authService.currentFbUser != null) {
        final profile = await _firestoreService.getUserProfile(_authService.currentFbUser!.uid);
        if (profile != null) {
          _currentUser = profile;
        }
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Sign Out User
  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    _currentUser = null;
    _setLoading(false);
  }

  /// Verify Security PIN entered by user
  bool verifyPin(String enteredPin) {
    if (_currentUser == null) return false;
    return SecurityService.verifyPin(enteredPin, _currentUser!.securityPinHash);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
