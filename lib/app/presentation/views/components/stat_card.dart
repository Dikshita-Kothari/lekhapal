
// Stat Card Component
import 'package:flutter/material.dart';
import 'package:lekhapal/app/theme/app_theme.dart';
class StatCard extends StatelessWidget {
  final String number;
  final String label;

  const StatCard({
    Key? key,
    required this.number,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: const TextStyle(
                  fontSize: AppTheme.fontSizeLg,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryStart,
                ),
              ),
              const SizedBox(height: AppTheme.spacingXs),
              Text(
                label,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeXs,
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