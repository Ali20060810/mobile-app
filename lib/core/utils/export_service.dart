import 'package:flutter/services.dart';
import '../../models/transaction_model.dart';
import 'formatters.dart';

/// ExportService handles exporting transaction history logs to CSV or formatted text.
class ExportService {
  /// Generate CSV string representation of transaction list
  static String generateCsv(List<TransactionModel> transactions) {
    final buffer = StringBuffer();
    buffer.writeln('Transaction ID,Date & Time,Type,Status,Sender,Recipient,Amount,Reference Code,Note');

    for (final txn in transactions) {
      final date = AppFormatters.formatDateTime(txn.timestamp).replaceAll(',', ' ');
      final note = txn.note.replaceAll(',', ' ');
      buffer.writeln(
        '${txn.id},$date,${txn.type},${txn.status},${txn.senderName},${txn.receiverName},${txn.amount},${txn.referenceCode},$note',
      );
    }

    return buffer.toString();
  }

  /// Copy CSV statement report to system clipboard
  static Future<void> copyStatementToClipboard(List<TransactionModel> transactions) async {
    final csvContent = generateCsv(transactions);
    await Clipboard.setData(ClipboardData(text: csvContent));
  }
}
