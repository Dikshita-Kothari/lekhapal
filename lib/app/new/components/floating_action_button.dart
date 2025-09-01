import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppFloatingActionButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String icon;
  final String? tooltip;

  const AppFloatingActionButton({
    Key? key,
    required this.onPressed,
    this.icon = '+',
    this.tooltip,
  }) : super(key: key);

  @override
  State<AppFloatingActionButton> createState() => _AppFloatingActionButtonState();
}

class _AppFloatingActionButtonState extends State<AppFloatingActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppTheme.animationDurationMedium,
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
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: AppTheme.fabSize,
              height: AppTheme.fabSize,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircle),
                boxShadow: [AppTheme.fabShadow],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircle),
                  onTap: widget.onPressed,
                  child: Center(
                    child: Text(
                      widget.icon,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeXxl,
                        color: Colors.white,
                        fontWeight: AppTheme.fontWeightBold,
                      ),
                    ),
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
