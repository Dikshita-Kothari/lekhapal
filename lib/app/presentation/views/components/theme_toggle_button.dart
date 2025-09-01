// Theme Toggle Button
import 'package:flutter/material.dart';
import 'package:lekhapal/app/theme/app_theme.dart';

class ThemeToggleButton extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onPressed;

  const ThemeToggleButton({
    Key? key,
    required this.isDarkMode,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.light
              ? AppTheme.lightBorderColor
              : AppTheme.darkBorderColor,
        ),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircle),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircle),
          onTap: onPressed,
          child: Center(
            child: Text(
              isDarkMode ? '☀️' : '🌙',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}