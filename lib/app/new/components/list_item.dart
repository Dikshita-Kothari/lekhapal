import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'status_chip.dart';

class ListItem extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? status;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Widget? leading;
  final bool showBorder;

  const ListItem({
    Key? key,
    required this.title,
    required this.subtitle,
    this.status,
    this.onTap,
    this.trailing,
    this.leading,
    this.showBorder = true,
  }) : super(key: key);

  @override
  State<ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _isHovered
            ? AppTheme.primaryStart.withOpacity(0.05)
            : Colors.transparent,
        border: widget.showBorder
            ? Border(
                bottom: BorderSide(
                  color: AppTheme.getBorderColor(context),
                  width: 1,
                ),
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (hovered) => setState(() => _isHovered = hovered),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingXl,
              vertical: AppTheme.spacingLg,
            ),
            child: Row(
              children: [
                if (widget.leading != null) ...[
                  widget.leading!,
                  const SizedBox(width: AppTheme.spacingLg),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row with title and status
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeMd,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                          ),
                          if (widget.status != null) ...[
                            const SizedBox(width: AppTheme.spacingSm),
                            StatusChip(status: widget.status!),
                          ],
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXs),
                      
                      // Subtitle
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSm,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                
                if (widget.trailing != null) ...[
                  const SizedBox(width: AppTheme.spacingLg),
                  widget.trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ListContainer extends StatelessWidget {
  final List<Widget> children;
  final bool hasResults;
  final Widget? emptyState;

  const ListContainer({
    Key? key,
    required this.children,
    this.hasResults = true,
    this.emptyState,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!hasResults && emptyState != null) {
      return emptyState!;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String icon;
  final String message;
  final String? actionText;
  final VoidCallback? onActionPressed;

  const EmptyState({
    Key? key,
    required this.icon,
    required this.message,
    this.actionText,
    this.onActionPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppTheme.spacingMassive,
        horizontal: AppTheme.spacingXl,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            icon,
            style: TextStyle(
              fontSize: AppTheme.fontSizeGigantic,
              color: AppTheme.getSecondaryTextColor(context).withOpacity(0.5),
            ),
          ),
          const SizedBox(height: AppTheme.spacingXl),
          Text(
            message,
            style: TextStyle(
              fontSize: AppTheme.fontSizeMd,
              color: AppTheme.getSecondaryTextColor(context),
            ),
            textAlign: TextAlign.center,
          ),
          if (actionText != null && onActionPressed != null) ...[
            const SizedBox(height: AppTheme.spacingXl),
            TextButton(
              onPressed: onActionPressed,
              child: Text(actionText!),
            ),
          ],
        ],
      ),
    );
  }
}
