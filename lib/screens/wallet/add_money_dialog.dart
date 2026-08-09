import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';

/// AddMoneyDialog lets users add funds to their wallet with preset chips & payment method selection.
class AddMoneyDialog extends StatefulWidget {
  const AddMoneyDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => const AddMoneyDialog(),
    );
  }

  @override
  State<AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<AddMoneyDialog> {
  final _amountController = TextEditingController();
  String _selectedMethod = 'Chase Visa Debit (**** 4921)';

  final List<double> _presetAmounts = [50, 100, 250, 500, 1000];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submitTopUp() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid deposit amount')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final txnProvider = Provider.of<TransactionProvider>(context, listen: false);

    final txn = await walletProvider.addMoney(
      authProvider: authProvider,
      transactionProvider: txnProvider,
      amount: amount,
      paymentMethod: _selectedMethod,
    );

    if (txn != null && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.success,
          content: Text('Successfully added \$${amount.toStringAsFixed(2)} to your wallet!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);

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
              Icon(Icons.add_circle_outline_rounded, color: AppTheme.success, size: 28),
              SizedBox(width: 10),
              Text(
                'Top Up Wallet Balance',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Preset Amount Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _presetAmounts.map((amt) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text('\$${amt.toInt()}'),
                    selected: _amountController.text == amt.toString(),
                    selectedColor: AppTheme.primaryLight,
                    labelStyle: TextStyle(
                      color: _amountController.text == amt.toString() ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _amountController.text = amt.toString();
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Custom Amount Input
          CustomTextField(
            controller: _amountController,
            labelText: 'Enter Amount (\$) *',
            hintText: '0.00',
            prefixIcon: Icons.attach_money_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 16),

          // Payment Method Selector Dropdown
          const Text(
            'Deposit Source',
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
                value: _selectedMethod,
                isExpanded: true,
                dropdownColor: AppTheme.darkCard,
                items: const [
                  DropdownMenuItem(
                    value: 'Chase Visa Debit (**** 4921)',
                    child: Text('Chase Visa Debit (**** 4921)'),
                  ),
                  DropdownMenuItem(
                    value: 'Bank of America (*9012)',
                    child: Text('Bank of America (*9012)'),
                  ),
                  DropdownMenuItem(
                    value: 'Apple Pay Direct',
                    child: Text('Apple Pay Direct'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedMethod = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 24),

          CustomButton(
            text: 'Confirm Top Up',
            isLoading: walletProvider.isProcessing,
            onPressed: _submitTopUp,
          ),
        ],
      ),
    );
  }
}
