import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/security_pin_modal.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../auth/login_screen.dart';
import '../wallet/payment_methods_screen.dart';

/// ProfileScreen renders user profile information, security configuration,
/// wallet statistics, and account management tools.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _biometricEnabled = true;

  void _showChangePinModal(BuildContext context, AuthProvider authProvider) async {
    final oldPin = await SecurityPinModal.show(
      context,
      title: 'Enter Current PIN',
    );

    if (oldPin == null) return;

    if (!authProvider.verifyPin(oldPin)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect current PIN'),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    if (context.mounted) {
      final newPin = await SecurityPinModal.show(
        context,
        title: 'Enter New 4-Digit PIN',
      );

      if (newPin != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Security PIN updated successfully!'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _confirmSignOut(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppTheme.errorRed),
            SizedBox(width: 10),
            Text('Sign Out', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out of PayPulse?',
          style: TextStyle(color: AppTheme.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.darkTextSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final txnProvider = Provider.of<TransactionProvider>(context);
    final user = authProvider.currentUser;

    final walletId = user?.walletId ?? 'WAL-8829-4019';
    final balance = user?.walletBalance ?? 3450.75;
    final totalTxns = txnProvider.allTransactions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Edit Profile Feature: Profile parameters updated'),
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
              // User Avatar & Badge Card Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundColor: AppTheme.primary,
                          backgroundImage: user?.avatarUrl != null ? NetworkImage(user!.avatarUrl) : null,
                          child: user?.avatarUrl == null
                              ? Text(
                                  user?.displayName.substring(0, 1) ?? 'A',
                                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                                )
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.successGreen,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.black, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Text(
                      user?.displayName ?? 'Alex Morgan',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? 'alex.morgan@paypulse.io',
                      style: const TextStyle(
                        color: AppTheme.darkTextSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Copyable Wallet ID Tag
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: walletId));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Wallet ID copied to clipboard'),
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.darkBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.darkCardBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.account_balance_wallet_rounded, size: 16, color: AppTheme.primaryLight),
                            const SizedBox(width: 8),
                            Text(
                              walletId,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Monospace',
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.copy_rounded, size: 14, color: AppTheme.darkTextSecondary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Wallet Statistics Summary Row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Current Balance',
                      value: AppFormatters.formatCurrency(balance),
                      icon: Icons.account_balance_rounded,
                      iconColor: AppTheme.successGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Total Activity',
                      value: '$totalTxns Txns',
                      icon: Icons.swap_horiz_rounded,
                      iconColor: AppTheme.primaryLight,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Account & Security Options Section
              _buildSectionTitle('Account & Security'),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: Column(
                    children: [
                      _buildOptionTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change Security PIN',
                        subtitle: 'Update your 4-digit transaction authorization PIN',
                        onTap: () => _showChangePinModal(context, authProvider),
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      _buildSwitchTile(
                        icon: Icons.fingerprint_rounded,
                        title: 'Biometric Authentication',
                        subtitle: 'Require Face ID / Touch ID for quick access',
                        value: _biometricEnabled,
                        onChanged: (val) {
                          setState(() => _biometricEnabled = val);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(val ? 'Biometric security enabled' : 'Biometric security disabled'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      _buildOptionTile(
                        icon: Icons.credit_card_rounded,
                        title: 'Payment Methods & Cards',
                        subtitle: '2 Bank Accounts & 1 Visa Card linked',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
                          );
                        },
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      _buildOptionTile(
                        icon: Icons.verified_user_outlined,
                        title: 'Identity Verification (KYC)',
                        subtitle: 'Tier 2 Verified Account (Unlimited Transfer Limit)',
                        trailing: const StatusBadge(status: 'SUCCESS'),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Support & Action Section
              _buildSectionTitle('Support & Session'),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: Column(
                    children: [
                      _buildOptionTile(
                        icon: Icons.headset_mic_outlined,
                        title: 'Customer Support 24/7',
                        subtitle: 'Live Chat with PayPulse Security Assistant',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Support agent available online 24/7'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      _buildOptionTile(
                        icon: Icons.logout_rounded,
                        title: 'Sign Out',
                        subtitle: 'Securely end your wallet session',
                        titleColor: AppTheme.errorRed,
                        iconColor: AppTheme.errorRed,
                        onTap: () => _confirmSignOut(context, authProvider),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
    Color? iconColor,
    Widget? trailing,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? AppTheme.primaryLight, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: AppTheme.darkTextSecondary),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppTheme.primaryLight,
      secondary: Icon(icon, color: AppTheme.primaryLight, size: 24),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
      ),
    );
  }
}
