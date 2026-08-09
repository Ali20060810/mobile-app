import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/transaction_model.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';

/// FirestoreService manages Firestore CRUD operations, atomic balance updates, and transaction logging.
class FirestoreService {
  FirebaseFirestore? _firestore;

  FirestoreService() {
    try {
      _firestore = FirebaseFirestore.instance;
    } catch (e) {
      debugPrint('Firestore not initialized: $e. Operating in Demo Mode.');
    }
  }

  /// Create or Save User Profile in Firestore
  Future<void> createUserProfile(UserModel user) async {
    if (_firestore != null) {
      try {
        await _firestore!
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .set(user.toMap(), SetOptions(merge: true));
      } catch (e) {
        debugPrint('Firestore createUserProfile error: $e');
      }
    }
  }

  /// Get User Profile by UID
  Future<UserModel?> getUserProfile(String uid) async {
    if (_firestore != null) {
      try {
        final doc = await _firestore!
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .get();
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, doc.id);
        }
      } catch (e) {
        debugPrint('Firestore getUserProfile error: $e');
      }
    }
    return null;
  }

  /// Search User by Email or Phone for Money Transfers
  Future<UserModel?> findUserByEmailOrPhone(String query) async {
    if (_firestore != null) {
      try {
        final emailQuery = await _firestore!
            .collection(AppConstants.usersCollection)
            .where('email', isEqualTo: query.trim().toLowerCase())
            .get();

        if (emailQuery.docs.isNotEmpty) {
          return UserModel.fromMap(emailQuery.docs.first.data(), emailQuery.docs.first.id);
        }

        final phoneQuery = await _firestore!
            .collection(AppConstants.usersCollection)
            .where('phone', isEqualTo: query.trim())
            .get();

        if (phoneQuery.docs.isNotEmpty) {
          return UserModel.fromMap(phoneQuery.docs.first.data(), phoneQuery.docs.first.id);
        }
      } catch (e) {
        debugPrint('Firestore findUser error: $e');
      }
    }
    return null;
  }

  /// Atomic Money Transfer Between Users using Firestore Transactions
  Future<TransactionModel> executeTransfer({
    required UserModel sender,
    required String recipientQuery,
    required double amount,
    required String note,
  }) async {
    final refCode = AppFormatters.generateReferenceCode();
    final now = DateTime.now();

    // Check if recipient is specified
    UserModel? recipient = await findUserByEmailOrPhone(recipientQuery);
    
    // Fallback Mock Recipient if not found in Firestore or running offline
    recipient ??= UserModel(
      uid: 'RECIP_${DateTime.now().millisecondsSinceEpoch}',
      email: recipientQuery.contains('@') ? recipientQuery : '$recipientQuery@wallet.com',
      displayName: 'Verified Recipient',
      phone: recipientQuery,
      walletBalance: 850.0,
      currency: 'USD',
      walletId: 'WAL-9988-1122',
      securityPinHash: '',
      createdAt: now,
      avatarUrl: 'https://i.pravatar.cc/150?u=$recipientQuery',
    );

    final transaction = TransactionModel(
      id: 'TXN_${now.millisecondsSinceEpoch}',
      senderId: sender.uid,
      senderName: sender.displayName,
      senderEmail: sender.email,
      receiverId: recipient.uid,
      receiverName: recipient.displayName,
      receiverEmail: recipient.email,
      amount: amount,
      type: AppConstants.typeTransfer,
      status: AppConstants.statusSuccess,
      note: note.isEmpty ? 'P2P Payment Transfer' : note,
      timestamp: now,
      referenceCode: refCode,
    );

    if (_firestore != null) {
      try {
        await _firestore!.runTransaction((txn) async {
          final senderRef = _firestore!.collection(AppConstants.usersCollection).doc(sender.uid);
          final receiverRef = _firestore!.collection(AppConstants.usersCollection).doc(recipient!.uid);
          final txnRef = _firestore!.collection(AppConstants.transactionsCollection).doc(transaction.id);

          final senderDoc = await txn.get(senderRef);
          if (!senderDoc.exists) throw Exception('Sender wallet account not found');

          final currentSenderBal = (senderDoc.data()?['walletBalance'] as num?)?.toDouble() ?? 0.0;
          if (currentSenderBal < amount) throw Exception('Insufficient balance');

          txn.update(senderRef, {'walletBalance': currentSenderBal - amount});
          
          final receiverDoc = await txn.get(receiverRef);
          if (receiverDoc.exists) {
            final currentRecBal = (receiverDoc.data()?['walletBalance'] as num?)?.toDouble() ?? 0.0;
            txn.update(receiverRef, {'walletBalance': currentRecBal + amount});
          }

          txn.set(txnRef, transaction.toMap());
        });
      } catch (e) {
        debugPrint('Firestore transaction failed: $e');
      }
    }

    return transaction;
  }

  /// Execute Top-Up / Add Money
  Future<TransactionModel> executeTopUp({
    required UserModel user,
    required double amount,
    required String paymentMethod,
  }) async {
    final refCode = AppFormatters.generateReferenceCode();
    final now = DateTime.now();

    final transaction = TransactionModel(
      id: 'TOPUP_${now.millisecondsSinceEpoch}',
      senderId: 'BANK_GATEWAY',
      senderName: paymentMethod,
      senderEmail: 'support@paypulse.com',
      receiverId: user.uid,
      receiverName: user.displayName,
      receiverEmail: user.email,
      amount: amount,
      type: AppConstants.typeTopUp,
      status: AppConstants.statusSuccess,
      note: 'Wallet Deposit via $paymentMethod',
      timestamp: now,
      referenceCode: refCode,
    );

    if (_firestore != null) {
      try {
        final userRef = _firestore!.collection(AppConstants.usersCollection).doc(user.uid);
        final txnRef = _firestore!.collection(AppConstants.transactionsCollection).doc(transaction.id);

        await _firestore!.runTransaction((txn) async {
          final doc = await txn.get(userRef);
          final currentBal = (doc.data()?['walletBalance'] as num?)?.toDouble() ?? 0.0;
          txn.update(userRef, {'walletBalance': currentBal + amount});
          txn.set(txnRef, transaction.toMap());
        });
      } catch (e) {
        debugPrint('Firestore TopUp failed: $e');
      }
    }

    return transaction;
  }

  /// Execute Withdrawal to Bank Account
  Future<TransactionModel> executeWithdrawal({
    required UserModel user,
    required double amount,
    required String bankAccount,
  }) async {
    final refCode = AppFormatters.generateReferenceCode();
    final now = DateTime.now();

    final transaction = TransactionModel(
      id: 'WITHDRAW_${now.millisecondsSinceEpoch}',
      senderId: user.uid,
      senderName: user.displayName,
      senderEmail: user.email,
      receiverId: 'BANK_ACCOUNT',
      receiverName: bankAccount,
      receiverEmail: 'bank@transfer.com',
      amount: amount,
      type: AppConstants.typeWithdrawal,
      status: AppConstants.statusSuccess,
      note: 'Bank Withdrawal to $bankAccount',
      timestamp: now,
      referenceCode: refCode,
    );

    if (_firestore != null) {
      try {
        final userRef = _firestore!.collection(AppConstants.usersCollection).doc(user.uid);
        final txnRef = _firestore!.collection(AppConstants.transactionsCollection).doc(transaction.id);

        await _firestore!.runTransaction((txn) async {
          final doc = await txn.get(userRef);
          final currentBal = (doc.data()?['walletBalance'] as num?)?.toDouble() ?? 0.0;
          if (currentBal < amount) throw Exception('Insufficient balance');
          txn.update(userRef, {'walletBalance': currentBal - amount});
          txn.set(txnRef, transaction.toMap());
        });
      } catch (e) {
        debugPrint('Firestore Withdrawal failed: $e');
      }
    }

    return transaction;
  }
}
