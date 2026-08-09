import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

/// SettingsScreen provides application configuration including default currency,
/// notification preferences, privacy policies, and app details.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedCurrency = 'USD (\$)';
  bool _pushNotifications = true;
  bool _emailReceipts = true;
  bool _requirePinOnLaunch = false;
  String _autoLockInterval = '1 Minute';

  final List<String> _currencies = ['USD (\$)', 'INR (₹)', 'EUR (€)', 'GBP (£)'];
  final List<String> _autoLockOptions = ['Immediately', '1 Minute', '5 Minutes', 'Never'];

  void _showCurrencySelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Display Currency',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              ..._currencies.map((currency) {
                final isSelected = _selectedCurrency == currency;
                return ListTile(
                  title: Text(
                    currency,
                    style: TextStyle(
                      color: isSelected ? AppTheme.primaryLight : Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppTheme.primaryLight)
                      : null,
                  onTap: () {
                    setState(() => _selectedCurrency = currency);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Display currency updated to $currency'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showLegalModal(String title, String bodyText) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(
            bodyText,
            style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Preferences Group
              _buildSectionHeader('Preferences & Regional'),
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
                      ListTile(
                        onTap: _showCurrencySelector,
                        leading: const Icon(Icons.currency_exchange_rounded, color: AppTheme.primaryLight),
                        title: const Text('Default Currency', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: Text(_selectedCurrency, style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.darkTextSecondary),
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      SwitchListTile(
                        value: _pushNotifications,
                        onChanged: (val) {
                          setState(() => _pushNotifications = val);
                        },
                        activeTrackColor: AppTheme.primaryLight,
                        secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.primaryLight),
                        title: const Text('Push Notifications', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Instant payment alerts & transfer updates', style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      SwitchListTile(
                        value: _emailReceipts,
                        onChanged: (val) {
                          setState(() => _emailReceipts = val);
                        },
                        activeTrackColor: AppTheme.primaryLight,
                        secondary: const Icon(Icons.mark_email_read_outlined, color: AppTheme.primaryLight),
                        title: const Text('Email Digital Receipts', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Receive official PDF receipts via email', style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Security Policies Group
              _buildSectionHeader('Security & App Lock'),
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
                      SwitchListTile(
                        value: _requirePinOnLaunch,
                        onChanged: (val) {
                          setState(() => _requirePinOnLaunch = val);
                        },
                        activeTrackColor: AppTheme.primaryLight,
                        secondary: const Icon(Icons.security_rounded, color: AppTheme.primaryLight),
                        title: const Text('Require PIN on Launch', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Authenticate PIN when opening application', style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      ListTile(
                        leading: const Icon(Icons.timer_outlined, color: AppTheme.primaryLight),
                        title: const Text('Auto-lock Interval', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: Text(_autoLockInterval, style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12)),
                        trailing: PopupMenuButton<String>(
                          icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: AppTheme.darkTextSecondary),
                          color: AppTheme.darkCard,
                          onSelected: (val) => setState(() => _autoLockInterval = val),
                          itemBuilder: (ctx) => _autoLockOptions
                              .map((opt) => PopupMenuItem(value: opt, child: Text(opt, style: const TextStyle(color: Colors.white))))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Legal & About Group
              _buildSectionHeader('Information & Legal'),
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
                      ListTile(
                        onTap: () => _showLegalModal(
                          'Terms of Service',
                          'Welcome to PayPulse Mobile Wallet.\n\nBy accessing and using our wallet services, you agree to comply with all bank-level encryption standards, PCI-DSS compliance regulations, and terms governing digital peer-to-peer transfers.\n\nTransactions authorized using your 4-digit PIN are final and legally binding. Ensure all recipient details are verified prior to confirmation.',
                        ),
                        leading: const Icon(Icons.description_outlined, color: AppTheme.primaryLight),
                        title: const Text('Terms of Service', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.darkTextSecondary),
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      ListTile(
                        onTap: () => _showLegalModal(
                          'Privacy Policy',
                          'Your privacy is our utmost priority.\n\nPayPulse utilizes end-to-end SHA-256 security hashing for user PINs and credentials. Personal transaction details are encrypted using industry standard protocols.\n\nWe do not sell user data to third parties. For inquiries regarding data handling, contact privacy@paypulse.io.',
                        ),
                        leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryLight),
                        title: const Text('Privacy Policy', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.darkTextSecondary),
                      ),
                      const Divider(height: 1, color: AppTheme.darkCardBorder),
                      ListTile(
                        onTap: () {
                          showLicensePage(
                            context: context,
                            applicationName: AppConstants.appName,
                            applicationVersion: 'v1.0.0+1',
                          );
                        },
                        leading: const Icon(Icons.code_rounded, color: AppTheme.primaryLight),
                        title: const Text('Open Source Licenses', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.darkTextSecondary),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // App Version Footer Branding
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppTheme.darkCard,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.primaryLight, size: 24),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    AppConstants.appName,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Version 1.0.0 (Build 100) • Enterprise Edition',
                    style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '© 2026 PayPulse Inc. All rights reserved.',
                    style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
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
}
