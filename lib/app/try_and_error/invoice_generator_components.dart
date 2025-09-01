import 'package:flutter/material.dart';
import 'invoice_generator_theme.dart';

// Splash Screen Component
class SplashScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String logo;

  const SplashScreen({
    Key? key,
    required this.title,
    required this.subtitle,
    this.logo = '📄',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: InvoiceGeneratorTheme.primaryGradient,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Logo
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1.0, end: 1.1),
              duration: const Duration(seconds: 2),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Center(
                      child: Text(
                        logo,
                        style: const TextStyle(fontSize: 40),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: InvoiceGeneratorTheme.spacingXl),
            Text(
              title,
              style: const TextStyle(
                fontSize: InvoiceGeneratorTheme.fontSizeXl,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: InvoiceGeneratorTheme.spacingSm),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: InvoiceGeneratorTheme.fontSizeMd,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Header Component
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
      padding: const EdgeInsets.symmetric(horizontal: InvoiceGeneratorTheme.spacingXs),
      child: Row(
        children: [
          leading ?? const SizedBox(width: 40),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: InvoiceGeneratorTheme.fontSizeLg,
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

// Back Button Component
class BackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const BackButton({
    Key? key,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        gradient: InvoiceGeneratorTheme.primaryGradient,
        borderRadius: BorderRadius.all(Radius.circular(InvoiceGeneratorTheme.borderRadiusCircle)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusCircle),
          onTap: onPressed,
          child: const Center(
            child: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

// Theme Toggle Button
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
              ? InvoiceGeneratorTheme.lightBorderColor
              : InvoiceGeneratorTheme.darkBorderColor,
        ),
        borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusCircle),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusCircle),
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

// Dashboard Card Component
class DashboardCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const DashboardCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusLarge),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingXl),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusMedium),
                  ),
                  child: Center(
                    child: Text(
                      icon,
                      style: const TextStyle(fontSize: 24, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: InvoiceGeneratorTheme.spacingLg),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: InvoiceGeneratorTheme.fontSizeMd,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: InvoiceGeneratorTheme.spacingXs),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: InvoiceGeneratorTheme.fontSizeSm,
                    color: Theme.of(context).brightness == Brightness.light
                        ? InvoiceGeneratorTheme.lightTextSecondary
                        : InvoiceGeneratorTheme.darkTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Stat Card Component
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
        padding: const EdgeInsets.all(InvoiceGeneratorTheme.spacingLg),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: const TextStyle(
                  fontSize: InvoiceGeneratorTheme.fontSizeLg,
                  fontWeight: FontWeight.bold,
                  color: InvoiceGeneratorTheme.primaryStart,
                ),
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXs),
              Text(
                label,
                style: TextStyle(
                  fontSize: InvoiceGeneratorTheme.fontSizeXs,
                  color: Theme.of(context).brightness == Brightness.light
                      ? InvoiceGeneratorTheme.lightTextSecondary
                      : InvoiceGeneratorTheme.darkTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// List Item Component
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
            horizontal: InvoiceGeneratorTheme.spacingXl,
            vertical: InvoiceGeneratorTheme.spacingLg,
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
                        fontSize: InvoiceGeneratorTheme.fontSizeMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (status != null) StatusChip(status: status!),
                ],
              ),
              const SizedBox(height: InvoiceGeneratorTheme.spacingXs),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: InvoiceGeneratorTheme.fontSizeSm,
                  color: Theme.of(context).brightness == Brightness.light
                      ? InvoiceGeneratorTheme.lightTextSecondary
                      : InvoiceGeneratorTheme.darkTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Status Chip Component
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
        backgroundColor = InvoiceGeneratorTheme.statusPaidBg;
        textColor = InvoiceGeneratorTheme.statusPaidText;
        break;
      case 'pending':
        backgroundColor = InvoiceGeneratorTheme.statusPendingBg;
        textColor = InvoiceGeneratorTheme.statusPendingText;
        break;
      case 'overdue':
        backgroundColor = InvoiceGeneratorTheme.statusOverdueBg;
        textColor = InvoiceGeneratorTheme.statusOverdueText;
        break;
      default:
        backgroundColor = InvoiceGeneratorTheme.statusPendingBg;
        textColor = InvoiceGeneratorTheme.statusPendingText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: InvoiceGeneratorTheme.spacingSm,
        vertical: InvoiceGeneratorTheme.spacingXs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusMedium),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: InvoiceGeneratorTheme.fontSizeXs,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}

// FAB Component
class FloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;

  const FloatingActionButton({
    Key? key,
    required this.onPressed,
    this.icon = Icons.add,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: InvoiceGeneratorTheme.primaryGradient,
        borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusCircle),
        boxShadow: [InvoiceGeneratorTheme.primaryShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusCircle),
          onTap: onPressed,
          child: Center(
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

// Primary Button Component
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const PrimaryButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: InvoiceGeneratorTheme.primaryGradient,
        borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusSmall),
        boxShadow: [InvoiceGeneratorTheme.primaryShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusSmall),
          onTap: isLoading ? null : onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: InvoiceGeneratorTheme.spacingXl,
              vertical: InvoiceGeneratorTheme.spacingMd,
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Text(
                text,
                style: const TextStyle(
                  fontSize: InvoiceGeneratorTheme.fontSizeMd,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Success Button Component
class SuccessButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;

  const SuccessButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: InvoiceGeneratorTheme.successGradient,
        borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusSmall),
        boxShadow: [InvoiceGeneratorTheme.primaryShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(InvoiceGeneratorTheme.borderRadiusSmall),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: InvoiceGeneratorTheme.spacingXl,
              vertical: InvoiceGeneratorTheme.spacingMd,
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 20),
                    SizedBox(width: InvoiceGeneratorTheme.spacingSm),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: InvoiceGeneratorTheme.fontSizeMd,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Detail Card Component
class DetailCard extends StatelessWidget {
  final String title;
  final List<DetailRow> rows;
  final Widget? trailing;

  DetailCard({
    Key? key,
    required this.title,
    required this.rows,
    this.trailing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(InvoiceGeneratorTheme.spacingXxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title.isNotEmpty) ...[
              Text(
                title,
                style: TextStyle(
                  fontSize: InvoiceGeneratorTheme.fontSizeMd,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: InvoiceGeneratorTheme.spacingLg),
            ],
            ...rows.map((row) => row),
            if (trailing != null) ...[
              SizedBox(height: InvoiceGeneratorTheme.spacingLg),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

// Detail Row Component
class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  DetailRow({
    Key? key,
    required this.label,
    required this.value,
    this.isTotal = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: InvoiceGeneratorTheme.spacingSm),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.light
                ? InvoiceGeneratorTheme.lightBorderColor
                : InvoiceGeneratorTheme.darkBorderColor,
            width: 1,
          ),
        ),
        color: isTotal
            ? InvoiceGeneratorTheme.primaryStart.withOpacity(0.05)
            : Colors.transparent,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.light
                  ? InvoiceGeneratorTheme.lightTextSecondary
                  : InvoiceGeneratorTheme.darkTextSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isTotal ? InvoiceGeneratorTheme.fontSizeMd : null,
            ),
          ),
        ],
      ),
    );
  }
}

// Form Container Component
class FormContainer extends StatelessWidget {
  final List<Widget> children;

  FormContainer({
    Key? key,
    required this.children,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(InvoiceGeneratorTheme.spacingXxl),
        child: Column(
          children: children,
        ),
      ),
    );
  }
}

// Form Group Component
class FormGroup extends StatelessWidget {
  final String label;
  final Widget child;

  FormGroup({
    Key? key,
    required this.label,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: InvoiceGeneratorTheme.fontSizeMd,
          ),
        ),
        SizedBox(height: InvoiceGeneratorTheme.spacingSm),
        child,
        SizedBox(height: InvoiceGeneratorTheme.spacingXl),
      ],
    );
  }
}

// Empty State Component
class EmptyState extends StatelessWidget {
  final String icon;
  final String message;

  EmptyState({
    Key? key,
    required this.icon,
    required this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: InvoiceGeneratorTheme.spacingXl,
          vertical: InvoiceGeneratorTheme.spacingXxxl * 2,
        ),
        child: Column(
          children: [
            Opacity(
              opacity: 0.5,
              child: Text(
                icon,
                style: TextStyle(
                  fontSize: 48,
                ),
              ),
            ),
            SizedBox(height: InvoiceGeneratorTheme.spacingXl),
            Text(
              message,
              style: TextStyle(
                fontSize: InvoiceGeneratorTheme.fontSizeMd,
                color: Theme.of(context).brightness == Brightness.light
                    ? InvoiceGeneratorTheme.lightTextSecondary
                    : InvoiceGeneratorTheme.darkTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}