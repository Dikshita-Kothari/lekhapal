import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AppButtonType { primary, secondary, danger, success }

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final bool isLoading;
  final bool fullWidth;
  final Widget? icon;
  final String? iconEmoji;
  final Gradient? gradient;
  final double? height;

  const AppButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.isLoading = false,
    this.fullWidth = false,
    this.icon,
    this.iconEmoji,
    this.gradient,
    this.height,
  }) : super(key: key);

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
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
      end: 0.95,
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

  LinearGradient _getGradient() {
    if (widget.gradient != null) {
      return widget.gradient as LinearGradient;
    }
    
    switch (widget.type) {
      case AppButtonType.primary:
        return AppTheme.primaryGradient;
      case AppButtonType.secondary:
        return AppTheme.secondaryGradient;
      case AppButtonType.danger:
        return AppTheme.warningGradient;
      case AppButtonType.success:
        return AppTheme.successGradient;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: widget.fullWidth ? double.infinity : null,
              constraints: BoxConstraints(
                minHeight: widget.height ?? AppTheme.buttonHeightMedium,
              ),
              decoration: BoxDecoration(
                gradient: widget.onPressed != null && !widget.isLoading
                    ? _getGradient()
                    : LinearGradient(
                        colors: [
                          AppTheme.getBorderColor(context),
                          AppTheme.getBorderColor(context),
                        ],
                      ),
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                boxShadow: widget.onPressed != null && !widget.isLoading
                    ? [
                        BoxShadow(
                          color: _getGradient().colors.first.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                  onTap: widget.isLoading ? null : widget.onPressed,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingXl,
                      vertical: AppTheme.spacingMd,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                      children: [
                        if (widget.isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        else ...[
                          if (widget.iconEmoji != null) ...[
                            Text(
                              widget.iconEmoji!,
                              style: const TextStyle(fontSize: AppTheme.iconSizeMedium),
                            ),
                            const SizedBox(width: AppTheme.spacingSm),
                          ],
                          if (widget.icon != null) ...[
                            widget.icon!,
                            const SizedBox(width: AppTheme.spacingSm),
                          ],
                          Flexible(
                            child: Text(
                              widget.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: (widget.onPressed != null && !widget.isLoading)
                                    ? Colors.white
                                    : AppTheme.getSecondaryTextColor(context),
                                fontSize: AppTheme.fontSizeMd,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ],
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

class AppSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool fullWidth;
  final Widget? icon;
  final String? iconEmoji;

  const AppSecondaryButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.fullWidth = true,
    this.icon,
    this.iconEmoji,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      height: AppTheme.buttonHeightMedium,
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: AppTheme.spacingSm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconEmoji != null) ...[
                  Text(
                    iconEmoji!,
                    style: const TextStyle(fontSize: AppTheme.iconSizeMedium),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                ],
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: AppTheme.spacingSm),
                ],
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.getTextColor(context),
                      fontSize: AppTheme.fontSizeSm,
                      fontWeight: AppTheme.fontWeightSemiBold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
