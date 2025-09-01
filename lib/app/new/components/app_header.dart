import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showThemeToggle;
  final VoidCallback? onThemeToggle;
  final bool isDarkMode;
  final bool showProfile;
  final VoidCallback? onProfilePressed;
  final bool showLogout;
  final VoidCallback? onLogoutPressed;
  final List<Widget>? additionalActions;

  const AppHeader({
    Key? key,
    required this.title,
    this.showBackButton = false,
    this.onBackPressed,
    this.showThemeToggle = true,
    this.onThemeToggle,
    this.isDarkMode = false,
    this.showProfile = true,
    this.onProfilePressed,
    this.showLogout = false,
    this.onLogoutPressed,
    this.additionalActions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppTheme.appBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl),
      child: Row(
        children: [
          // Back button or spacer
          if (showBackButton)
            GestureDetector(
              onTap: onBackPressed ?? () => Navigator.of(context).pop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircle),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: AppTheme.iconSizeMedium,
                ),
              ),
            )
          else
            const SizedBox(width: 40),
          
          const SizedBox(width: AppTheme.spacingLg),
          
          // Title
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppTheme.getTextColor(context),
                fontSize: AppTheme.fontSizeXxl,
                fontWeight: AppTheme.fontWeightBold,
              ),
            ),
          ),
          
          // Actions
          Row(
            children: [
              // Additional actions
              if (additionalActions != null) ...additionalActions!,
              
              // Theme toggle
              if (showThemeToggle)
                _HeaderButton(
                  icon: isDarkMode ? '☀️' : '🌙',
                  onTap: onThemeToggle,
                ),
              
              // Profile button
              if (showProfile) ...[
                if (showThemeToggle) const SizedBox(width: AppTheme.spacingSm),
                _HeaderButton(
                  icon: '👤',
                  onTap: onProfilePressed,
                ),
              ],
              
              // Logout button
              if (showLogout) ...[
                const SizedBox(width: AppTheme.spacingSm),
                _HeaderButton(
                  icon: '🚪',
                  onTap: onLogoutPressed,
                  gradient: AppTheme.secondaryGradient,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppTheme.appBarHeight);
}

class _HeaderButton extends StatefulWidget {
  final String icon;
  final VoidCallback? onTap;
  final LinearGradient? gradient;

  const _HeaderButton({
    Key? key,
    required this.icon,
    this.onTap,
    this.gradient,
  }) : super(key: key);

  @override
  State<_HeaderButton> createState() => __HeaderButtonState();
}

class __HeaderButtonState extends State<_HeaderButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppTheme.animationDurationFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: widget.gradient == null ? AppTheme.getCardColor(context) : null,
                gradient: widget.gradient,
                border: widget.gradient == null
                    ? Border.all(color: AppTheme.getBorderColor(context))
                    : null,
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircle),
                boxShadow: widget.gradient != null
                    ? [
                        BoxShadow(
                          color: widget.gradient!.colors.first.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  widget.icon,
                  style: TextStyle(
                    fontSize: AppTheme.iconSizeMedium,
                    color: widget.gradient != null ? Colors.white : null,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
