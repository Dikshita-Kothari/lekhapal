
// List Item Component
import 'package:flutter/material.dart';
import 'package:lekhapal/app/theme/app_theme.dart';
import 'package:lekhapal/app/presentation/views/components/status_chip.dart';
class ListItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? status;
  final VoidCallback onTap;

  const ListItem({
    Key? key,
    required this.title,
    required this.subtitle,
    this.status,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingXl,
            vertical: AppTheme.spacingLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (status != null) StatusChip(status: status!),
                ],
              ),
              const SizedBox(height: AppTheme.spacingXs),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeSm,
                  color: Theme.of(context).brightness == Brightness.light
                      ? AppTheme.lightTextSecondary
                      : AppTheme.darkTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}