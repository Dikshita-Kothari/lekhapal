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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        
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
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? AppTheme.spacingXxl : AppTheme.spacingLg,
                  vertical: isWide ? AppTheme.spacingXl : AppTheme.spacingMd,
                ),
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      SizedBox(width: isWide ? AppTheme.spacingLg : AppTheme.spacingMd),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header row with title and status
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.title,
                                  style: TextStyle(
                                    fontSize: isWide ? AppTheme.fontSizeMd : AppTheme.fontSizeSm,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              if (widget.status != null) ...[
                                SizedBox(width: isWide ? AppTheme.spacingSm : AppTheme.spacingXs),
                                StatusChip(status: widget.status!),
                              ],
                            ],
                          ),
                          
                          SizedBox(height: isWide ? AppTheme.spacingXs : 2),
                          
                          // Subtitle
                          Text(
                            widget.subtitle,
                            style: TextStyle(
                              fontSize: isWide ? AppTheme.fontSizeSm : AppTheme.fontSizeXs,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    
                    if (widget.trailing != null) ...[
                      SizedBox(width: isWide ? AppTheme.spacingLg : AppTheme.spacingMd),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        final isTall = constraints.maxHeight > 400;
        
        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: isTall ? 200 : 150,
            maxHeight: constraints.maxHeight * 0.8,
          ),
          padding: EdgeInsets.symmetric(
            vertical: isTall ? AppTheme.spacingXxl : AppTheme.spacingXl,
            horizontal: isWide ? AppTheme.spacingXxl : AppTheme.spacingLg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    icon,
                    style: TextStyle(
                      fontSize: isWide ? AppTheme.fontSizeGigantic : AppTheme.fontSizeMassive,
                      color: AppTheme.getSecondaryTextColor(context).withOpacity(0.5),
                    ),
                  ),
                ),
                SizedBox(height: isTall ? AppTheme.spacingXl : AppTheme.spacingLg),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: isWide ? AppTheme.fontSizeMd : AppTheme.fontSizeSm,
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                if (actionText != null && onActionPressed != null) ...[
                  SizedBox(height: isTall ? AppTheme.spacingXl : AppTheme.spacingLg),
                  TextButton(
                    onPressed: onActionPressed,
                    child: Text(
                      actionText!,
                      style: TextStyle(
                        fontSize: isWide ? AppTheme.fontSizeMd : AppTheme.fontSizeSm,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
