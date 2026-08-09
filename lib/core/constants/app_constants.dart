/// App-wide Constants, Configuration & Security Rules
class AppConstants {
  static const String appName = 'PayPulse';
  static const String appTagline = 'Fast • Secure • Digital Wallet';
  static const String appVersion = 'v1.0.0';

  // Currency Configuration
  static const String currencySymbol = '\$';
  static const String currencyCode = 'USD';

  // Firebase Firestore Collection Names
  static const String usersCollection = 'users';
  static const String transactionsCollection = 'transactions';
  static const String walletsCollection = 'wallets';

  // Security & Transaction Limits
  static const double minTransactionAmount = 1.0;
  static const double maxTransactionAmount = 10000.0;
  static const double dailyTransactionLimit = 25000.0;
  static const double withdrawalFeePercentage = 0.015; // 1.5% fee
  static const double minWithdrawalFee = 0.50;

  // RegEx Input Validation Patterns
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );
  static final RegExp phoneRegex = RegExp(
    r'^\+?[1-9]\d{1,14}$',
  );
  static final RegExp pinRegex = RegExp(
    r'^\d{4}$',
  );

  // Status Strings
  static const String statusSuccess = 'success';
  static const String statusPending = 'pending';
  static const String statusFailed = 'failed';

  // Transaction Types
  static const String typeTransfer = 'transfer';
  static const String typeTopUp = 'topup';
  static const String typeWithdrawal = 'withdrawal';
}
