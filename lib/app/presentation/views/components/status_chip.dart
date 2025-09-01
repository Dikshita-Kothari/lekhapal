// Status Chip Component
import 'package:flutter/material.dart';
import 'package:lekhapal/app/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({
    Key? key,
    required this.status,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'paid':
        backgroundColor = AppTheme.statusPaidBg;
        textColor = AppTheme.statusPaidText;
        break;
      case 'pending':
        backgroundColor = AppTheme.statusPendingBg;
        textColor = AppTheme.statusPendingText;
        break;
      case 'overdue':
        backgroundColor = AppTheme.statusOverdueBg;
        textColor = AppTheme.statusOverdueText;
        break;
      default:
        backgroundColor = AppTheme.statusPendingBg;
        textColor = AppTheme.statusPendingText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSm,
        vertical: AppTheme.spacingXs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: AppTheme.fontSizeXs,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}