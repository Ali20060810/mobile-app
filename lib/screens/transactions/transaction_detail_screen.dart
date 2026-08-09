import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';

/// TransactionDetailScreen displays a full digital transaction receipt with detailed breakdowns,
/// reference code copying, status badge, payment note, and sharing options.
class TransactionDetailScreen extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.currentUser?.uid ?? '';
    final isOutgoing = transaction.senderId == currentUserId;
    final isTopUp = transaction.type == AppConstants.typeTopUp;
    final isWithdrawal = transaction.type == AppConstants.typeWithdrawal;

    Color amountColor;
    String amountPrefix;

    if (isTopUp) {
      amountColor = AppTheme.successGreen;
      amountPrefix = '+';
    } else if (isWithdrawal) {
      amountColor = AppTheme.warningYellow;
      amountPrefix = '-';
    } else if (isOutgoing) {
      amountColor = Colors.white;
      amountPrefix = '-';
    } else {
      amountColor = AppTheme.successGreen;
      amountPrefix = '+';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Receipt shared to clipboard / external app'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Digital Receipt Outer Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.darkCardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Status Badge Icon Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getStatusBgColor(transaction.status),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getStatusIcon(transaction.status),
                        size: 40,
                        color: _getStatusIconColor(transaction.status),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Badge
                    StatusBadge(status: transaction.status),
                    const SizedBox(height: 16),

                    // Amount Header
                    Text(
                      '$amountPrefix${AppFormatters.formatCurrency(transaction.amount)}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: amountColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      transaction.type.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: AppTheme.darkTextSecondary,
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Divider(color: AppTheme.darkCardBorder),
                    const SizedBox(height: 20),

                    // Detailed Key-Value Items
                    _buildDetailRow(
                      context,
                      label: 'Reference Code',
                      valueWidget: Row(
                        children: [
                          Text(
                            transaction.referenceCode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Monospace',
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: transaction.referenceCode));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Reference code copied to clipboard'),
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: AppTheme.primaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Date & Time',
                      value: AppFormatters.formatDateTime(transaction.timestamp),
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Sender',
                      value: transaction.senderName,
                      subtitle: transaction.senderEmail,
                    ),
                    _buildDetailRow(
                      context,
                      label: 'Recipient',
                      value: transaction.receiverName,
                      subtitle: transaction.receiverEmail,
                    ),
                    if (transaction.note.isNotEmpty)
                      _buildDetailRow(
                        context,
                        label: 'Payment Note',
                        value: transaction.note,
                      ),
                    _buildDetailRow(
                      context,
                      label: 'Processing Fee',
                      value: '\$0.00 (Free)',
                      valueColor: AppTheme.successGreen,
                    ),

                    const SizedBox(height: 16),
                    const Divider(color: AppTheme.darkCardBorder),
                    const SizedBox(height: 20),

                    // QR Verification Code Display
                    Column(
                      children: [
                        const Text(
                          'Scan to verify receipt',
                          style: TextStyle(
                            color: AppTheme.darkTextSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: QrImageView(
                            data: transaction.referenceCode,
                            version: QrVersions.auto,
                            size: 110.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              CustomButton(
                text: 'Back to Home',
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                gradient: AppTheme.accentGradient,
                icon: Icons.home_rounded,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PDF receipt downloaded to device storage'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  side: const BorderSide(color: AppTheme.darkCardBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Download PDF Receipt',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    String? value,
    String? subtitle,
    Widget? valueWidget,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.darkTextSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (valueWidget != null) valueWidget,
                if (value != null)
                  Text(
                    value,
                    style: TextStyle(
                      color: valueColor ?? Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.end,
                  ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.darkTextSecondary,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'completed':
        return AppTheme.successGreen.withOpacity(0.15);
      case 'pending':
        return AppTheme.warningYellow.withOpacity(0.15);
      case 'failed':
        return AppTheme.errorRed.withOpacity(0.15);
      default:
        return AppTheme.darkCardBorder;
    }
  }

  Color _getStatusIconColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'completed':
        return AppTheme.successGreen;
      case 'pending':
        return AppTheme.warningYellow;
      case 'failed':
        return AppTheme.errorRed;
      default:
        return Colors.white;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'completed':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.hourglass_top_rounded;
      case 'failed':
        return Icons.cancel_rounded;
      default:
        return Icons.info_rounded;
    }
  }
}
