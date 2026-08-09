import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/balance_card.dart';
import '../../core/widgets/transaction_tile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';
import '../transactions/send_money_screen.dart';
import '../transactions/receive_money_screen.dart';
import '../transactions/transaction_detail_screen.dart';
import '../wallet/add_money_dialog.dart';
import '../wallet/withdraw_money_dialog.dart';
import '../../models/contact_model.dart';

/// HomeDashboardScreen displays user balance card, quick action buttons, quick contacts, and recent transactions.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);
    final transactionProvider = Provider.of<TransactionProvider>(context);

    final user = authProvider.currentUser;
    final transactions = transactionProvider.filteredTransactions;
    final recentTxns = transactions.take(4).toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header: User Greeting & Avatar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.primary,
                        backgroundImage: user?.avatarUrl != null ? NetworkImage(user!.avatarUrl) : null,
                        child: user?.avatarUrl == null
                            ? Text(
                                user?.displayName.substring(0, 1) ?? 'U',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Good day 👋',
                            style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
                          ),
                          Text(
                            user?.displayName ?? 'Valued Customer',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.darkCard,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 20),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notifications: All wallet services active')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Hero Balance Card
              BalanceCard(
                balance: user?.walletBalance ?? 0.0,
                walletId: user?.walletId ?? 'WAL-0000-0000',
                userName: user?.displayName ?? 'PayPulse User',
                isVisible: walletProvider.isBalanceVisible,
                onToggleVisibility: walletProvider.toggleBalanceVisibility,
              ),
              const SizedBox(height: 24),

              // Quick Actions Grid (Send, Receive, Add, Withdraw)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionButton(
                    context,
                    label: 'Send',
                    icon: Icons.send_rounded,
                    gradient: AppTheme.accentGradient,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SendMoneyScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    context,
                    label: 'Receive',
                    icon: Icons.qr_code_scanner_rounded,
                    color: const Color(0xFF6366F1),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ReceiveMoneyScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    context,
                    label: 'Top Up',
                    icon: Icons.add_circle_outline_rounded,
                    color: const Color(0xFF10B981),
                    onTap: () => AddMoneyDialog.show(context),
                  ),
                  _buildActionButton(
                    context,
                    label: 'Withdraw',
                    icon: Icons.account_balance_outlined,
                    color: const Color(0xFFF59E0B),
                    onTap: () => WithdrawMoneyDialog.show(context),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Quick Pay Contacts Carousel
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quick Pay Contacts',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SendMoneyScreen()),
                      );
                    },
                    child: const Text(
                      'More',
                      style: TextStyle(color: AppTheme.primaryLight, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: ContactModel.sampleContacts.length,
                  itemBuilder: (context, index) {
                    final contact = ContactModel.sampleContacts[index];
                    return _buildContactItem(context, contact: contact);
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Recent Transactions Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to index 2 (Transactions Tab)
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(color: AppTheme.primaryLight, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Recent Transactions List
              if (recentTxns.isEmpty) ...[
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(
                    child: Text('No transactions yet.', style: TextStyle(color: AppTheme.darkTextSecondary)),
                  ),
                ),
              ] else ...[
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recentTxns.length,
                  itemBuilder: (context, index) {
                    final txn = recentTxns[index];
                    return TransactionTile(
                      transaction: txn,
                      currentUserId: user?.uid ?? '',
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
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    LinearGradient? gradient,
    Color? color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: gradient,
              color: color,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: (color ?? AppTheme.primary).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(BuildContext context, {required ContactModel contact}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SendMoneyScreen(prefilledRecipient: contact.email),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppTheme.primary,
              backgroundImage: NetworkImage(contact.avatarUrl),
            ),
            const SizedBox(height: 6),
            Text(
              contact.name.split(' ').first,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
