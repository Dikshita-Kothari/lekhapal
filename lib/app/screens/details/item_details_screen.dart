import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class ItemDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> item;

  const ItemDetailsScreen({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _editItem() {
    Navigator.pushNamed(
      context,
      '/add-item',
      arguments: {'item': widget.item, 'isEdit': true},
    ).then((result) {
      if (result != null) {
        setState(() {
          // Update item data if edited
        });
      }
    });
  }

  void _deleteItem() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this item? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Item deleted successfully'),
                    backgroundColor: AppTheme.warningStart,
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Item Details',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Item Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacingXxl),
                      decoration: BoxDecoration(
                        gradient: AppTheme.warningGradient,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                        boxShadow: [AppTheme.getShadow(context)],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                            ),
                            child: const Icon(
                              Icons.inventory,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingLg),
                          Text(
                            widget.item['name'] ?? 'Unknown Item',
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeXl,
                              fontWeight: AppTheme.fontWeightBold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            widget.item['sku'] ?? 'No SKU',
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeMd,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.spacingSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacingLg,
                              vertical: AppTheme.spacingXs,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.item['status']).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                              border: Border.all(
                                color: _getStatusColor(widget.item['status']),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              widget.item['status']?.toUpperCase() ?? 'UNKNOWN',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXs,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: _getStatusColor(widget.item['status']),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                    
                    // Basic Information
                    _buildSectionCard(
                      'Basic Information',
                      [
                        _buildInfoRow('Name', widget.item['name'] ?? 'Not provided'),
                        _buildInfoRow('SKU', widget.item['sku'] ?? 'Not provided'),
                        _buildInfoRow('Description', widget.item['description'] ?? 'Not provided'),
                        _buildInfoRow('Category', widget.item['category'] ?? 'Not provided'),
                        _buildInfoRow('Status', widget.item['status'] ?? 'Not provided'),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Pricing Information
                    _buildSectionCard(
                      'Pricing Information',
                      [
                        _buildInfoRow('Selling Price', '\$${widget.item['price']?.toStringAsFixed(2) ?? '0.00'}'),
                        _buildInfoRow('Cost Price', '\$${widget.item['cost']?.toStringAsFixed(2) ?? '0.00'}'),
                        _buildInfoRow('Tax Rate', '${widget.item['taxRate']?.toString() ?? '0'}%'),
                        _buildInfoRow('Profit Margin', _calculateProfitMargin()),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Inventory Information
                    _buildSectionCard(
                      'Inventory Information',
                      [
                        _buildInfoRow('Quantity', '${widget.item['quantity'] ?? 0}'),
                        _buildInfoRow('Unit', widget.item['unit'] ?? 'Not specified'),
                        _buildInfoRow('Total Value', _calculateTotalValue()),
                      ],
                    ),
                    
                    if (widget.item['notes'] != null && widget.item['notes'].isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Additional Information
                      _buildSectionCard(
                        'Additional Information',
                        [
                          _buildInfoRow('Notes', widget.item['notes'] ?? 'Not provided'),
                        ],
                      ),
                    ],
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Edit Item',
                            onPressed: _editItem,
                            gradient: AppTheme.primaryGradient,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingLg),
                        Expanded(
                          child: AppButton(
                            text: 'Delete',
                            onPressed: _deleteItem,
                            gradient: AppTheme.secondaryGradient,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      case 'discontinued':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _calculateProfitMargin() {
    final price = widget.item['price'] ?? 0.0;
    final cost = widget.item['cost'] ?? 0.0;
    if (cost == 0) return 'N/A';
    final margin = ((price - cost) / cost) * 100;
    return '${margin.toStringAsFixed(1)}%';
  }

  String _calculateTotalValue() {
    final price = widget.item['price'] ?? 0.0;
    final quantity = widget.item['quantity'] ?? 0;
    final total = price * quantity;
    return '\$${total.toStringAsFixed(2)}';
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingXxl),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppTheme.fontSizeLg,
              fontWeight: AppTheme.fontWeightSemiBold,
              color: AppTheme.getTextColor(context),
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSm,
                fontWeight: AppTheme.fontWeightMedium,
                color: AppTheme.getSecondaryTextColor(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSm,
                color: AppTheme.getTextColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
