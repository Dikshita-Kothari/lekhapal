import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({
    Key? key,
    required this.status,
  }) : super(key: key);

  Color _getBackgroundColor() {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'active':
      case 'completed':
        return AppTheme.statusPaidBg;
      case 'pending':
      case 'draft':
      case 'available':
        return AppTheme.statusPendingBg;
      case 'overdue':
      case 'cancelled':
      case 'inactive':
        return AppTheme.statusOverdueBg;
      default:
        return AppTheme.statusPendingBg;
    }
  }

  Color _getTextColor() {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'active':
      case 'completed':
        return AppTheme.statusPaidText;
      case 'pending':
      case 'draft':
      case 'available':
        return AppTheme.statusPendingText;
      case 'overdue':
      case 'cancelled':
      case 'inactive':
        return AppTheme.statusOverdueText;
      default:
        return AppTheme.statusPendingText;
    }
  }

  String _getDisplayText() {
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      child: Text(
        _getDisplayText(),
        style: TextStyle(
          fontSize: AppTheme.fontSizeXs,
          fontWeight: AppTheme.fontWeightMedium,
          color: _getTextColor(),
        ),
      ),
    );
  }
}
