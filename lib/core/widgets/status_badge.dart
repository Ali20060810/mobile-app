import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// StatusBadge renders status chips (Success, Pending, Failed) with matching color palettes.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;
    String label;

    switch (status.toLowerCase()) {
      case 'success':
        bg = AppTheme.success.withOpacity(0.15);
        fg = AppTheme.success;
        icon = Icons.check_circle_rounded;
        label = 'Success';
        break;
      case 'pending':
        bg = AppTheme.warning.withOpacity(0.15);
        fg = AppTheme.warning;
        icon = Icons.access_time_rounded;
        label = 'Pending';
        break;
      case 'failed':
        bg = AppTheme.error.withOpacity(0.15);
        fg = AppTheme.error;
        icon = Icons.error_rounded;
        label = 'Failed';
        break;
      default:
        bg = Colors.grey.withOpacity(0.15);
        fg = Colors.grey;
        icon = Icons.info_outline;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
