import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../providers/auth_provider.dart';

/// ReceiveMoneyScreen displays recipient QR code, shareable wallet ID, and payment request link.
class ReceiveMoneyScreen extends StatelessWidget {
  const ReceiveMoneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final walletId = user?.walletId ?? 'WAL-8829-4019';
    final userEmail = user?.email ?? 'alex.morgan@paypulse.io';

    final qrData = 'paypulse://transfer?walletId=$walletId&email=$userEmail';

    return Scaffold(
      appBar: AppBar(title: const Text('Receive Payments')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // User Info Card
              CircleAvatar(
                radius: 36,
                backgroundColor: AppTheme.primary,
                backgroundImage: user?.avatarUrl != null ? NetworkImage(user!.avatarUrl) : null,
              ),
              const SizedBox(height: 12),
              Text(
                user?.displayName ?? 'PayPulse User',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                userEmail,
                style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 14),
              ),
              const SizedBox(height: 28),

              // QR Code Card Container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 200.0,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                      dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Scan this QR code with any PayPulse app to pay instantly',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Wallet ID Copy Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR WALLET ID',
                          style: TextStyle(color: AppTheme.darkTextSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppFormatters.formatWalletId(walletId),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Monospace'),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, color: AppTheme.primaryLight),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied Wallet ID: $walletId to clipboard')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Share Payment Link',
                icon: Icons.share_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Payment Link shared: https://paypulse.me/$walletId')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
