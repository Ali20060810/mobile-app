import 'package:flutter/material.dart';
import '../../models/transaction_model.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

/// TransactionTile renders a transaction item with direction indicator, avatar, and receipt tap.
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final String currentUserId;
  final VoidCallback onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOutgoing = transaction.senderId == currentUserId;
    final isTopUp = transaction.type == AppConstants.typeTopUp;

    IconData iconData;
    Color iconColor;
    String title;

    if (isTopUp) {
      iconData = Icons.add_card_rounded;
      iconColor = AppTheme.success;
      title = 'Money Deposit';
    } else if (isOutgoing) {
      iconData = Icons.arrow_upward_rounded;
      iconColor = AppTheme.error;
      title = 'Sent to ${transaction.receiverName}';
    } else {
      iconData = Icons.arrow_downward_rounded;
      iconColor = AppTheme.success;
      title = 'Received from ${transaction.senderName}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(iconData, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Text(
                AppFormatters.formatDate(transaction.timestamp),
                style: const TextStyle(fontSize: 12, color: AppTheme.darkTextSecondary),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: transaction.status),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isOutgoing ? "-" : "+"}${AppFormatters.formatCurrency(transaction.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: isOutgoing ? AppTheme.error : AppTheme.success,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              AppFormatters.formatTime(transaction.timestamp),
              style: const TextStyle(fontSize: 11, color: AppTheme.darkTextSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
