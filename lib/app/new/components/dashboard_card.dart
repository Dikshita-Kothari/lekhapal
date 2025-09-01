import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DashboardCard extends StatefulWidget {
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
  State<DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<DashboardCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppTheme.animationDurationMedium,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.02),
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
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.getCardColor(context),
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                  border: Border.all(color: AppTheme.getBorderColor(context)),
                  boxShadow: [
                    AppTheme.getShadow(context),
                    if (_animationController.value > 0.1) AppTheme.hoverShadow,
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                    onTap: widget.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingXl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon container
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: widget.gradient,
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                            ),
                            child: Center(
                              child: Text(
                                widget.icon,
                                style: const TextStyle(
                                  fontSize: AppTheme.iconSizeMedium,
                                  color: Colors.white,
                                ),
                              ),
                            ),  
                          ),
                          
                          const SizedBox(height: AppTheme.spacingLg),
                          
                          // Title
                          Flexible(
                            child: Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeMd,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: AppTheme.getTextColor(context),
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXs),
                          
                          // Subtitle
                          Flexible(
                            child: Text(
                              widget.subtitle,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeSm,
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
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

class StatCard extends StatelessWidget {
  final String number;
  final String label;
  final Color? numberColor;

  const StatCard({
    Key? key,
    required this.number,
    required this.label,
    this.numberColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: AppTheme.fontSizeXxl,
              fontWeight: AppTheme.fontWeightBold,
              color: numberColor ?? AppTheme.primaryStart,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(
            label,
            style: TextStyle(
              fontSize: AppTheme.fontSizeXs,
              color: AppTheme.getSecondaryTextColor(context),
              fontWeight: AppTheme.fontWeightMedium,
            ),
          ),
        ],
      ),
    );
  }
}
