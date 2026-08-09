import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../core/constants/app_constants.dart';

/// Filter options for transaction history screen
enum TransactionFilter { all, transfer, topup, withdrawal, success, pending, failed }

/// TransactionProvider manages history list, filtering, searching, and status queries.
class TransactionProvider extends ChangeNotifier {
  final List<TransactionModel> _transactions = [];
  TransactionFilter _currentFilter = TransactionFilter.all;
  String _searchQuery = '';

  List<TransactionModel> get allTransactions => List.unmodifiable(_transactions);
  TransactionFilter get currentFilter => _currentFilter;
  String get searchQuery => _searchQuery;

  TransactionProvider() {
    _loadSampleTransactions();
  }

  /// Initialize with realistic sample transaction history
  void _loadSampleTransactions() {
    final now = DateTime.now();

    _transactions.addAll([
      TransactionModel(
        id: 'TXN-998241',
        senderId: 'USR_882910',
        senderName: 'Alex Morgan',
        senderEmail: 'alex.morgan@paypulse.io',
        receiverId: 'USR_49201',
        receiverName: 'Sarah Jenkins',
        receiverEmail: 'sarah.j@gmail.com',
        amount: 250.00,
        type: AppConstants.typeTransfer,
        status: AppConstants.statusSuccess,
        note: 'Dinner & Drinks bill split',
        timestamp: now.subtract(const Duration(hours: 3)),
        referenceCode: 'REF-20260808-4102',
      ),
      TransactionModel(
        id: 'TOPUP-77401',
        senderId: 'BANK_GATEWAY',
        senderName: 'Chase Visa ****4921',
        senderEmail: 'support@paypulse.com',
        receiverId: 'USR_882910',
        receiverName: 'Alex Morgan',
        receiverEmail: 'alex.morgan@paypulse.io',
        amount: 1000.00,
        type: AppConstants.typeTopUp,
        status: AppConstants.statusSuccess,
        note: 'Direct Deposit Top Up',
        timestamp: now.subtract(const Duration(days: 1, hours: 2)),
        referenceCode: 'REF-20260807-9921',
      ),
      TransactionModel(
        id: 'TXN-883102',
        senderId: 'USR_10293',
        senderName: 'TechCorp Software',
        senderEmail: 'payouts@techcorp.io',
        receiverId: 'USR_882910',
        receiverName: 'Alex Morgan',
        receiverEmail: 'alex.morgan@paypulse.io',
        amount: 850.50,
        type: AppConstants.typeTransfer,
        status: AppConstants.statusSuccess,
        note: 'Freelance Project Payout',
        timestamp: now.subtract(const Duration(days: 2, hours: 5)),
        referenceCode: 'REF-20260806-1182',
      ),
      TransactionModel(
        id: 'WITH-33921',
        senderId: 'USR_882910',
        senderName: 'Alex Morgan',
        senderEmail: 'alex.morgan@paypulse.io',
        receiverId: 'BANK_ACCOUNT',
        receiverName: 'Bank of America (*9012)',
        receiverEmail: 'bank@boa.com',
        amount: 300.00,
        type: AppConstants.typeWithdrawal,
        status: AppConstants.statusPending,
        note: 'Express Bank Withdrawal',
        timestamp: now.subtract(const Duration(days: 3, hours: 1)),
        referenceCode: 'REF-20260805-3391',
      ),
      TransactionModel(
        id: 'TXN-11029',
        senderId: 'USR_882910',
        senderName: 'Alex Morgan',
        senderEmail: 'alex.morgan@paypulse.io',
        receiverId: 'USR_66281',
        receiverName: 'Michael Brown',
        receiverEmail: 'mbrown@tech.org',
        amount: 120.00,
        type: AppConstants.typeTransfer,
        status: AppConstants.statusFailed,
        note: 'Subscription Renewal (Card Expired)',
        timestamp: now.subtract(const Duration(days: 4, hours: 8)),
        referenceCode: 'REF-20260804-0012',
      ),
    ]);
  }

  /// Get filtered and searched list of transactions
  List<TransactionModel> get filteredTransactions {
    return _transactions.where((txn) {
      // Filter logic
      bool matchesFilter = true;
      switch (_currentFilter) {
        case TransactionFilter.transfer:
          matchesFilter = txn.type == AppConstants.typeTransfer;
          break;
        case TransactionFilter.topup:
          matchesFilter = txn.type == AppConstants.typeTopUp;
          break;
        case TransactionFilter.withdrawal:
          matchesFilter = txn.type == AppConstants.typeWithdrawal;
          break;
        case TransactionFilter.success:
          matchesFilter = txn.status == AppConstants.statusSuccess;
          break;
        case TransactionFilter.pending:
          matchesFilter = txn.status == AppConstants.statusPending;
          break;
        case TransactionFilter.failed:
          matchesFilter = txn.status == AppConstants.statusFailed;
          break;
        case TransactionFilter.all:
          matchesFilter = true;
          break;
      }

      // Search query logic
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesQuery = txn.senderName.toLowerCase().contains(q) ||
            txn.receiverName.toLowerCase().contains(q) ||
            txn.referenceCode.toLowerCase().contains(q) ||
            txn.note.toLowerCase().contains(q) ||
            txn.amount.toString().contains(q);
        return matchesFilter && matchesQuery;
      }

      return matchesFilter;
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Newest first
  }

  /// Set transaction status filter
  void setFilter(TransactionFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  /// Set search query text
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Add newly created transaction to history
  void addTransaction(TransactionModel txn) {
    _transactions.insert(0, txn);
    notifyListeners();
  }
}
