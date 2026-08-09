import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'custom_button.dart';

/// SecurityPinModal prompts user to enter 4-digit PIN before approving transfers or withdrawals.
class SecurityPinModal extends StatefulWidget {
  final String title;
  final String amountText;
  final Function(String pin) onPinConfirmed;

  const SecurityPinModal({
    super.key,
    required this.title,
    this.amountText = '',
    required this.onPinConfirmed,
  });

  static Future<String?> show(
    BuildContext context, {
    required String title,
    String amountText = '',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SecurityPinModal(
        title: title,
        amountText: amountText,
        onPinConfirmed: (pin) => Navigator.pop(context, pin),
      ),
    );
  }

  @override
  State<SecurityPinModal> createState() => _SecurityPinModalState();
}

class _SecurityPinModalState extends State<SecurityPinModal> {
  String _pin = '';
  String? _error;

  void _onKeyPress(String digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin += digit;
        _error = null;
      });
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _error = null;
      });
    }
  }

  void _submit() {
    if (_pin.length < 4) {
      setState(() {
        _error = 'Please enter complete 4-digit PIN';
      });
      return;
    }
    widget.onPinConfirmed(_pin);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Icon(Icons.shield_outlined, color: AppTheme.primaryLight, size: 40),
          const SizedBox(height: 12),
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (widget.amountText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Confirm payment of ${widget.amountText}',
              style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 14),
            ),
          ],
          const SizedBox(height: 24),

          // PIN Dots Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final isFilled = index < _pin.length;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFilled ? AppTheme.primaryLight : Colors.transparent,
                  border: Border.all(
                    color: isFilled ? AppTheme.primaryLight : AppTheme.darkTextSecondary,
                    width: 2,
                  ),
                ),
              );
            }),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 13)),
          ],
          const SizedBox(height: 28),

          // Custom Numeric Keypad
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              if (index == 9) return const SizedBox.shrink();
              if (index == 10) {
                return _buildKey('0', () => _onKeyPress('0'));
              }
              if (index == 11) {
                return InkWell(
                  onTap: _onBackspace,
                  borderRadius: BorderRadius.circular(12),
                  child: const Center(
                    child: Icon(Icons.backspace_outlined, color: Colors.white70),
                  ),
                );
              }
              final digit = (index + 1).toString();
              return _buildKey(digit, () => _onKeyPress(digit));
            },
          ),
          const SizedBox(height: 24),

          CustomButton(
            text: 'Authorize Transaction',
            onPressed: _pin.length == 4 ? _submit : null,
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
