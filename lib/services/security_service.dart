import 'dart:convert';
import 'package:crypto/crypto.dart';

/// SecurityService provides SHA-256 PIN hashing, input sanitization, and security validations.
class SecurityService {
  /// Hash 4-digit security PIN using SHA-256 with a salt
  static String hashPin(String pin) {
    const salt = 'PayPulse_Secure_Wallet_Salt_2026';
    final bytes = utf8.encode('$pin$salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verify entered PIN against stored SHA-256 hash
  static bool verifyPin(String enteredPin, String storedHash) {
    if (storedHash.isEmpty) return true; // Demo default
    final hashedEntered = hashPin(enteredPin);
    return hashedEntered == storedHash;
  }

  /// Sanitize user text inputs to prevent XSS / malicious injection
  static String sanitizeInput(String text) {
    return text.replaceAll(RegExp(r'[<>]'), '').trim();
  }

  /// Validate transaction amount against min/max limits
  static String? validateAmount(double amount, double currentBalance, {bool isWithdrawal = false}) {
    if (amount <= 0) {
      return 'Amount must be greater than \$0.00';
    }
    if (amount < 1.0) {
      return 'Minimum transaction amount is \$1.00';
    }
    if (amount > 10000.0) {
      return 'Maximum single transaction limit is \$10,000.00';
    }
    if (isWithdrawal || amount > currentBalance) {
      if (amount > currentBalance) {
        return 'Insufficient wallet balance (\$${currentBalance.toStringAsFixed(2)})';
      }
    }
    return null;
  }
}
