
// Header Component
import 'package:flutter/material.dart';
import 'package:lekhapal/app/theme/app_theme.dart';
import 'package:lekhapal/app/presentation/views/components/theme_toggle_button.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onThemeToggle;
  final bool isDarkMode;

  const AppHeader({
    Key? key,
    required this.title,
    this.leading,
    this.trailing,
    this.onThemeToggle,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXs),
      child: Row(
        children: [
          leading ?? const SizedBox(width: 40),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeLg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          trailing ??
              (onThemeToggle != null
                  ? ThemeToggleButton(
                isDarkMode: isDarkMode,
                onPressed: onThemeToggle!,
              )
                  : const SizedBox(width: 40)),
        ],
      ),
    );
  }
}