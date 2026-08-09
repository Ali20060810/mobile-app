import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/security_pin_modal.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../models/contact_model.dart';
import 'transaction_detail_screen.dart';

/// SendMoneyScreen allows users to transfer funds to other registered users with PIN authorization.
class SendMoneyScreen extends StatefulWidget {
  final String? prefilledRecipient;

  const SendMoneyScreen({super.key, this.prefilledRecipient});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _recipientController;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final List<double> _quickAmounts = [10, 25, 50, 100, 250];

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController(text: widget.prefilledRecipient ?? '');
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onSendMoney() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final recipient = _recipientController.text.trim();
    final note = _noteController.text.trim();

    // 1. Show PIN Authorization Modal Sheet
    final enteredPin = await SecurityPinModal.show(
      context,
      title: 'Authorize Payment',
      amountText: AppFormatters.formatCurrency(amount),
    );

    if (enteredPin == null || !mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final txnProvider = Provider.of<TransactionProvider>(context, listen: false);

    // 2. Execute Transfer Logic
    final txn = await walletProvider.transferMoney(
      authProvider: authProvider,
      transactionProvider: txnProvider,
      recipientQuery: recipient,
      amount: amount,
      note: note,
      enteredPin: enteredPin,
    );

    if (txn != null && mounted) {
      // 3. Open Digital Receipt Screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TransactionDetailScreen(transaction: txn),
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
    final currentBalance = authProvider.currentUser?.walletBalance ?? 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Send Money')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Available Balance Indicator Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.darkCardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Available Balance:',
                        style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 14),
                      ),
                      Text(
                        AppFormatters.formatCurrency(currentBalance),
                        style: const TextStyle(
                          color: AppTheme.primaryLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Frequent Payees Selection Row
                const Text(
                  'Select Frequent Payee',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: ContactModel.sampleContacts.length,
                    itemBuilder: (context, index) {
                      final contact = ContactModel.sampleContacts[index];
                      final isSelected = _recipientController.text.trim() == contact.email;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _recipientController.text = contact.email;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primary.withOpacity(0.3) : AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppTheme.primaryLight : AppTheme.darkCardBorder,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: AppTheme.primary,
                                backgroundImage: NetworkImage(contact.avatarUrl),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contact.name,
                                    style: TextStyle(
                                      color: isSelected ? AppTheme.primaryLight : Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    contact.email,
                                    style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Recipient Email / Phone Input
                CustomTextField(
                  controller: _recipientController,
                  labelText: 'Recipient Email or Phone Number *',
                  hintText: 'e.g. sarah.j@gmail.com or +15552345678',
                  prefixIcon: Icons.alternate_email_rounded,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter recipient email or phone' : null,
                ),
                const SizedBox(height: 20),

                // Transfer Amount Input
                CustomTextField(
                  controller: _amountController,
                  labelText: 'Transfer Amount (\$) *',
                  hintText: '0.00',
                  prefixIcon: Icons.attach_money_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter transfer amount';
                    final amt = double.tryParse(val.trim());
                    if (amt == null || amt <= 0) return 'Enter valid amount greater than \$0';
                    if (amt > currentBalance) return 'Amount exceeds available balance';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Quick Amount Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickAmounts.map((amt) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          label: Text('\$${amt.toInt()}'),
                          backgroundColor: AppTheme.darkCard,
                          labelStyle: const TextStyle(color: AppTheme.primaryLight, fontWeight: FontWeight.bold),
                          onPressed: () {
                            setState(() {
                              _amountController.text = amt.toString();
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Note / Purpose
                CustomTextField(
                  controller: _noteController,
                  labelText: 'Payment Note / Reference (Optional)',
                  hintText: 'e.g. Dinner bill split, rent payment...',
                  prefixIcon: Icons.note_alt_outlined,
                ),
                const SizedBox(height: 32),

                // Send Button
                CustomButton(
                  text: 'Review & Pay',
                  icon: Icons.lock_outline_rounded,
                  isLoading: walletProvider.isProcessing,
                  onPressed: _onSendMoney,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
