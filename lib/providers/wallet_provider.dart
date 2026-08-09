import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import '../services/security_service.dart';
import 'auth_provider.dart';
import 'transaction_provider.dart';

/// WalletProvider manages wallet balances, P2P money transfers, top-ups, and bank withdrawals.
class WalletProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  bool _isProcessing = false;
  String? _errorMessage;
  bool _isBalanceVisible = true;

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  bool get isBalanceVisible => _isBalanceVisible;

  void toggleBalanceVisibility() {
    _isBalanceVisible = !_isBalanceVisible;
    notifyListeners();
  }

  /// Perform P2P Transfer between users
  Future<TransactionModel?> transferMoney({
    required AuthProvider authProvider,
    required TransactionProvider transactionProvider,
    required String recipientQuery,
    required double amount,
    required String note,
    required String enteredPin,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final currentUser = authProvider.currentUser;
      if (currentUser == null) {
        throw Exception('User is not authenticated');
      }

      // 1. Validate PIN
      if (!authProvider.verifyPin(enteredPin)) {
        throw Exception('Invalid 4-digit Security PIN');
      }

      // 2. Validate Amount & Balance
      final amtErr = SecurityService.validateAmount(amount, currentUser.walletBalance);
      if (amtErr != null) {
        throw Exception(amtErr);
      }

      // 3. Execute Atomic Transfer
      final txn = await _firestoreService.executeTransfer(
        sender: currentUser,
        recipientQuery: SecurityService.sanitizeInput(recipientQuery),
        amount: amount,
        note: SecurityService.sanitizeInput(note),
      );

      // 4. Update Local State
      final newBalance = currentUser.walletBalance - amount;
      authProvider.updateBalance(newBalance);
      transactionProvider.addTransaction(txn);

      _isProcessing = false;
      notifyListeners();
      return txn;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  /// Top-up / Add Money to Wallet
  Future<TransactionModel?> addMoney({
    required AuthProvider authProvider,
    required TransactionProvider transactionProvider,
    required double amount,
    required String paymentMethod,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final currentUser = authProvider.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');

      if (amount <= 0 || amount > 10000) {
        throw Exception('Enter valid deposit amount between \$1 and \$10,000');
      }

      final txn = await _firestoreService.executeTopUp(
        user: currentUser,
        amount: amount,
        paymentMethod: paymentMethod,
      );

      final newBalance = currentUser.walletBalance + amount;
      authProvider.updateBalance(newBalance);
      transactionProvider.addTransaction(txn);

      _isProcessing = false;
      notifyListeners();
      return txn;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  /// Withdraw Money to Bank Account
  Future<TransactionModel?> withdrawMoney({
    required AuthProvider authProvider,
    required TransactionProvider transactionProvider,
    required double amount,
    required String bankName,
    required String accountNumber,
    required String enteredPin,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final currentUser = authProvider.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');

      if (!authProvider.verifyPin(enteredPin)) {
        throw Exception('Invalid Security PIN');
      }

      final amtErr = SecurityService.validateAmount(amount, currentUser.walletBalance, isWithdrawal: true);
      if (amtErr != null) throw Exception(amtErr);

      final txn = await _firestoreService.executeWithdrawal(
        user: currentUser,
        amount: amount,
        bankAccount: '$bankName ($accountNumber)',
      );

      final newBalance = currentUser.walletBalance - amount;
      authProvider.updateBalance(newBalance);
      transactionProvider.addTransaction(txn);

      _isProcessing = false;
      notifyListeners();
      return txn;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }
}
