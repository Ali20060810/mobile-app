import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/transaction_tile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../core/utils/export_service.dart';
import 'transaction_detail_screen.dart';

/// TransactionHistoryScreen displays searchable, filterable transaction records with dates, times, senders, receivers, and statuses.
class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final txnProvider = Provider.of<TransactionProvider>(context);
    final transactions = txnProvider.filteredTransactions;
    final currentUserId = authProvider.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Export Statement CSV',
            onPressed: () async {
              await ExportService.copyStatementToClipboard(transactions);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${transactions.length} transactions exported to CSV clipboard!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: TextField(
              onChanged: txnProvider.setSearchQuery,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by name, email, ref code, or amount...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.darkTextSecondary),
                suffixIcon: txnProvider.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.darkTextSecondary),
                        onPressed: () => txnProvider.setSearchQuery(''),
                      )
                    : null,
              ),
            ),
          ),

          // Status Filter Horizontal Chip Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            child: Row(
              children: [
                _buildFilterChip(context, txnProvider, 'All', TransactionFilter.all),
                _buildFilterChip(context, txnProvider, 'P2P Transfers', TransactionFilter.transfer),
                _buildFilterChip(context, txnProvider, 'Top-Ups', TransactionFilter.topup),
                _buildFilterChip(context, txnProvider, 'Withdrawals', TransactionFilter.withdrawal),
                _buildFilterChip(context, txnProvider, 'Success', TransactionFilter.success),
                _buildFilterChip(context, txnProvider, 'Pending', TransactionFilter.pending),
                _buildFilterChip(context, txnProvider, 'Failed', TransactionFilter.failed),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Transaction List
          Expanded(
            child: transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.darkTextSecondary),
                        SizedBox(height: 16),
                        Text(
                          'No transactions match your query',
                          style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final txn = transactions[index];
                      return TransactionTile(
                        transaction: txn,
                        currentUserId: currentUserId,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TransactionDetailScreen(transaction: txn),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    TransactionProvider provider,
    String label,
    TransactionFilter filter,
  ) {
    final isSelected = provider.currentFilter == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: AppTheme.primaryLight,
        backgroundColor: AppTheme.darkCard,
        labelStyle: TextStyle(
          color: isSelected ? Colors.black : AppTheme.darkTextPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
        onSelected: (selected) {
          if (selected) provider.setFilter(filter);
        },
      ),
    );
  }
}
