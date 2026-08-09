import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// AppFormatters provides consistent date, time, currency, and string masking formats.
class AppFormatters {
  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  /// Format amount as currency string, e.g. "$1,250.50"
  static String formatCurrency(double amount) {
    return _currencyFormatter.format(amount);
  }

  /// Format date to readable string, e.g. "Aug 08, 2026"
  static String formatDate(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  /// Format time to 12-hour format, e.g. "01:35 PM"
  static String formatTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  /// Format full timestamp, e.g. "Aug 08, 2026 at 01:35 PM"
  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} at ${formatTime(dateTime)}';
  }

  /// Generate a unique transaction reference code, e.g. "REF-20260808-9812"
  static String generateReferenceCode() {
    final now = DateTime.now();
    final dateStr = DateFormat('yyyyMMdd').format(now);
    final randomDigits = (1000 + (now.microsecondsSinceEpoch % 9000)).toString();
    return 'REF-$dateStr-$randomDigits';
  }

  /// Mask email for privacy, e.g. "a***x@example.com"
  static String maskEmail(String email) {
    if (!email.contains('@')) return email;
    final parts = email.split('@');
    final name = parts[0];
    if (name.length <= 2) return '${name[0]}*@${parts[1]}';
    return '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}@${parts[1]}';
  }

  /// Format Wallet ID into readable blocks, e.g. "WAL-8921-4091"
  static String formatWalletId(String walletId) {
    if (walletId.startsWith('WAL-')) return walletId;
    return 'WAL-${walletId.substring(0, 4)}-${walletId.substring(walletId.length - 4)}';
  }
}
