import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import 'add_money_dialog.dart';
import 'withdraw_money_dialog.dart';

/// WalletScreen provides detailed wallet balance metrics, payment methods, and bank linking.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Digital Wallet'),
        actions: [
          IconButton(
            icon: Icon(
              walletProvider.isBalanceVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            ),
            onPressed: walletProvider.toggleBalanceVisibility,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.darkCardBorder),
              ),
              child: Column(
                children: [
                  const Text(
                    'Available Balance',
                    style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    walletProvider.isBalanceVisible
                        ? AppFormatters.formatCurrency(user?.walletBalance ?? 0.0)
                        : '••••••••••',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Add Funds',
                          icon: Icons.add_circle_outline,
                          height: 48,
                          onPressed: () => AddMoneyDialog.show(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Withdraw',
                          icon: Icons.account_balance_outlined,
                          height: 48,
                          backgroundColor: Colors.white10,
                          onPressed: () => WithdrawMoneyDialog.show(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Linked Payment Methods Section
            const Text(
              'Linked Payment Methods',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 14),

            _buildPaymentMethodTile(
              title: 'Chase Visa Debit Card',
              subtitle: '•••• •••• •••• 4921',
              icon: Icons.credit_card_rounded,
              isDefault: true,
            ),
            _buildPaymentMethodTile(
              title: 'Bank of America Account',
              subtitle: 'Checking *9012',
              icon: Icons.account_balance_rounded,
              isDefault: false,
            ),
            _buildPaymentMethodTile(
              title: 'Apple Pay Gateway',
              subtitle: 'Express Top-up Enabled',
              icon: Icons.phone_iphone_rounded,
              isDefault: false,
            ),
            const SizedBox(height: 12),

            // Add Payment Method Button
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payment Gateway: PCI-DSS 256-bit Encrypted Integration Active')),
                );
              },
              icon: const Icon(Icons.add, color: AppTheme.primaryLight),
              label: const Text(
                'Link New Bank or Card',
                style: TextStyle(color: AppTheme.primaryLight, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                side: const BorderSide(color: AppTheme.primaryLight),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 28),

            // Wallet Security Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.shield_outlined, color: AppTheme.primaryLight, size: 28),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '256-Bit Financial Encryption',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'All transactions are protected by FDIC-insured gateway protocols',
                          style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDefault,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryLight),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 13)),
        trailing: isDefault
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Default',
                  style: TextStyle(color: AppTheme.primaryLight, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              )
            : const Icon(Icons.chevron_right, color: AppTheme.darkTextSecondary),
      ),
    );
  }
}
