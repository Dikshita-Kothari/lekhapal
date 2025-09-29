import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/product_controller.dart';
import '../../models/product.dart';

class ItemDetailsScreen extends StatefulWidget {
  final Product product;

  const ItemDetailsScreen({
    Key? key,
    required this.product,
  }) : super(key: key);

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  late ProductController _productController;

  @override
  void initState() {
    super.initState();
    _productController = Get.find<ProductController>();
  }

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
      arguments: {'product': widget.product, 'isEdit': true},
    ).then((result) {
      if (result != null) {
        _productController.refresh();
        // Stay on details screen to show updated data
      }
    });
  }

  Product? get _currentProduct {
    return _productController.products.firstWhereOrNull((p) => p.id == widget.product.id);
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
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await _productController.deleteProductSafe(widget.product.id!);
                if (success) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.of(context).pop(); // Go back to list
                  }
                } else {
                  // Show error message if deletion failed
                  if (mounted && _productController.error.value.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_productController.error.value),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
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
              child: Obx(() {
                final currentProduct = _currentProduct;
                if (currentProduct == null) {
                  return const Center(
                    child: Text('Product not found'),
                  );
                }
                
                return SingleChildScrollView(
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
                              currentProduct.name,
                              style: const TextStyle(
                                fontSize: AppTheme.fontSizeXl,
                                fontWeight: AppTheme.fontWeightBold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppTheme.spacingXs),
                            Text(
                              currentProduct.hsnCode ?? 'No HSN Code',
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
                                color: Colors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                border: Border.all(
                                  color: Colors.green,
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeXs,
                                  fontWeight: AppTheme.fontWeightSemiBold,
                                  color: Colors.green,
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
                          _buildInfoRow('Name', currentProduct.name),
                          _buildInfoRow('HSN Code', currentProduct.hsnCode ?? 'Not provided'),
                          _buildInfoRow('Description', currentProduct.description ?? 'Not provided'),
                          _buildInfoRow('Unit', currentProduct.unit ?? 'Not provided'),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Pricing Information
                      _buildSectionCard(
                        'Pricing Information',
                        [
                          _buildInfoRow('Rate', '₹${currentProduct.rate.toStringAsFixed(2)}'),
                          _buildInfoRow('Tax Rate', '${currentProduct.taxPercent?.toStringAsFixed(1) ?? '0.0'}%'),
                          _buildInfoRow('Rate with Tax', _calculateRateWithTax(currentProduct)),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Additional Information
                      _buildSectionCard(
                        'Additional Information',
                        [
                          _buildInfoRow('Created At', _formatDate(currentProduct.createdAt)),
                          _buildInfoRow('Updated At', _formatDate(currentProduct.updatedAt)),
                        ],
                      ),
                      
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
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _calculateRateWithTax(Product product) {
    final rate = product.rate;
    final taxPercent = product.taxPercent ?? 0.0;
    final rateWithTax = rate + (rate * taxPercent / 100);
    return '₹${rateWithTax.toStringAsFixed(2)}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
