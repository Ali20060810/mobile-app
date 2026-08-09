import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';

/// PaymentMethodsScreen allows managing linked bank accounts and Visa/Mastercard debit cards.
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<Map<String, String>> _methods = [
    {
      'id': 'PM_01',
      'type': 'Visa Debit Card',
      'title': 'Chase Sapphire Preferred',
      'subtitle': 'Expires 08/28 • **** 4921',
      'isDefault': 'true',
      'brand': 'VISA',
    },
    {
      'id': 'PM_02',
      'type': 'Bank Account',
      'title': 'Bank of America Checking',
      'subtitle': 'Routing 121000358 • **** 9012',
      'isDefault': 'false',
      'brand': 'BANK',
    },
    {
      'id': 'PM_03',
      'type': 'Mastercard',
      'title': 'Capital One Venture',
      'subtitle': 'Expires 11/27 • **** 8810',
      'isDefault': 'false',
      'brand': 'MC',
    },
  ];

  void _showAddCardModal() {
    final cardController = TextEditingController();
    final expController = TextEditingController();
    final cvvController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Link New Card or Bank',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cardController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Card Number',
                  hintText: '4532 •••• •••• 8912',
                  prefixIcon: Icon(Icons.credit_card, color: AppTheme.primaryLight),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: expController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Expiry (MM/YY)',
                        hintText: '12/28',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: cvvController,
                      style: const TextStyle(color: Colors.white),
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'CVV Security Code',
                        hintText: '•••',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Link Payment Method',
                onPressed: () {
                  if (cardController.text.isNotEmpty) {
                    setState(() {
                      _methods.add({
                        'id': 'PM_04',
                        'type': 'Visa Debit Card',
                        'title': 'Linked Card (*${cardController.text.substring(cardController.text.length - 4)})',
                        'subtitle': 'Expires ${expController.text} • Active',
                        'isDefault': 'false',
                        'brand': 'VISA',
                      });
                    });
                  }
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Payment method linked successfully'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                gradient: AppTheme.accentGradient,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Payment Methods'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Linked Bank Accounts & Debit Cards',
                style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 14),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView.builder(
                  itemCount: _methods.length,
                  itemBuilder: (context, index) {
                    final pm = _methods[index];
                    final isDefault = pm['isDefault'] == 'true';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDefault ? AppTheme.primaryLight : AppTheme.darkCardBorder,
                          width: isDefault ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.darkBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            pm['brand'] == 'BANK' ? Icons.account_balance_rounded : Icons.credit_card_rounded,
                            color: AppTheme.primaryLight,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              pm['title']!,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            if (isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'DEFAULT',
                                  style: TextStyle(color: AppTheme.primaryLight, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          pm['subtitle']!,
                          style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.more_vert_rounded, color: AppTheme.darkTextSecondary),
                          onPressed: () {
                            setState(() {
                              for (var item in _methods) {
                                item['isDefault'] = 'false';
                              }
                              pm['isDefault'] = 'true';
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${pm['title']} set as default payment method'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),

              CustomButton(
                text: 'Add New Bank or Card',
                onPressed: _showAddCardModal,
                gradient: AppTheme.accentGradient,
                icon: Icons.add_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
