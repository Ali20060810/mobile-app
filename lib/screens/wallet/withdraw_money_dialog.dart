import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/security_pin_modal.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';

/// WithdrawMoneyDialog manages bank account withdrawals with fee calculations and PIN verification.
class WithdrawMoneyDialog extends StatefulWidget {
  const WithdrawMoneyDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => const WithdrawMoneyDialog(),
    );
  }

  @override
  State<WithdrawMoneyDialog> createState() => _WithdrawMoneyDialogState();
}

class _WithdrawMoneyDialogState extends State<WithdrawMoneyDialog> {
  final _amountController = TextEditingController();
  final _accountController = TextEditingController(text: 'checking-9012');
  String _selectedBank = 'Bank of America';

  @override
  void dispose() {
    _amountController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  void _proceedWithdrawal() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (amount <= 0 || amount > (authProvider.currentUser?.walletBalance ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount within your wallet balance')),
      );
      return;
    }

    // Prompt Security PIN
    final enteredPin = await SecurityPinModal.show(
      context,
      title: 'Authorize Withdrawal',
      amountText: '\$${amount.toStringAsFixed(2)}',
    );

    if (enteredPin == null || !mounted) return;

    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final txnProvider = Provider.of<TransactionProvider>(context, listen: false);

    final txn = await walletProvider.withdrawMoney(
      authProvider: authProvider,
      transactionProvider: txnProvider,
      amount: amount,
      bankName: _selectedBank,
      accountNumber: _accountController.text.trim(),
      enteredPin: enteredPin,
    );

    if (txn != null && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.success,
          content: Text('Withdrawal request of \$${amount.toStringAsFixed(2)} submitted successfully!'),
        ),
      );
    } else if (walletProvider.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppTheme.error, content: Text(walletProvider.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    final enteredAmt = double.tryParse(_amountController.text) ?? 0.0;
    final fee = enteredAmt * AppConstants.withdrawalFeePercentage;
    final netPayout = (enteredAmt - fee) > 0 ? (enteredAmt - fee) : 0.0;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: const [
              Icon(Icons.account_balance_outlined, color: AppTheme.warning, size: 28),
              SizedBox(width: 10),
              Text(
                'Withdraw Funds to Bank',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Available: ${AppFormatters.formatCurrency(authProvider.currentUser?.walletBalance ?? 0.0)}',
            style: const TextStyle(color: AppTheme.primaryLight, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Amount Field
          CustomTextField(
            controller: _amountController,
            labelText: 'Withdrawal Amount (\$) *',
            hintText: '0.00',
            prefixIcon: Icons.attach_money_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),

          // Destination Bank Dropdown
          const Text(
            'Destination Bank',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFD1D5DB)),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedBank,
                isExpanded: true,
                dropdownColor: AppTheme.darkCard,
                items: const [
                  DropdownMenuItem(value: 'Bank of America', child: Text('Bank of America')),
                  DropdownMenuItem(value: 'Chase Bank', child: Text('Chase Bank')),
                  DropdownMenuItem(value: 'Wells Fargo', child: Text('Wells Fargo')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedBank = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Payout Calculation Summary Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Service Fee (1.5%):', style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 13)),
                    Text('-\$${fee.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.error, fontSize: 13)),
                  ],
                ),
                const Divider(color: Colors.white10, height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Est. Payout to Bank:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text(
                      '\$${netPayout.toStringAsFixed(2)}',
                      style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          CustomButton(
            text: 'Authorize & Transfer',
            isLoading: walletProvider.isProcessing,
            onPressed: _proceedWithdrawal,
          ),
        ],
      ),
    );
  }
}
