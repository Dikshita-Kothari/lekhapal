import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/providers/theme_provider.dart';
import '../../components/app_button.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_dropdown.dart';
import '../../theme/app_theme.dart';
import '../../controllers/product_controller.dart';
import '../../models/product.dart';

class AddItemForm extends StatefulWidget {
  final Product? item;
  final bool isEdit;

  const AddItemForm({
    Key? key,
    this.item,
    this.isEdit = false,
  }) : super(key: key);

  @override
  State<AddItemForm> createState() => _AddItemFormState();
}

class _AddItemFormState extends State<AddItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rateController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _hsnCodeController = TextEditingController();
  final _unitController = TextEditingController();
  final _taxPercentController = TextEditingController();
  
  bool _isLoading = false;
  late final ProductController _productController;

  @override
  void initState() {
    super.initState();
    _productController = Get.find<ProductController>();
    
    if (widget.isEdit && widget.item != null) {
      _nameController.text = widget.item!.name;
      _rateController.text = widget.item!.rate.toString();
      _descriptionController.text = widget.item!.description ?? '';
      _hsnCodeController.text = widget.item!.hsnCode ?? '';
      _unitController.text = widget.item!.unit ?? '';
      _taxPercentController.text = widget.item!.taxPercent?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rateController.dispose();
    _descriptionController.dispose();
    _hsnCodeController.dispose();
    _unitController.dispose();
    _taxPercentController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final product = Product(
        id: widget.item?.id,
        name: _nameController.text.trim(),
        rate: double.parse(_rateController.text.trim()),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        hsnCode: _hsnCodeController.text.trim().isEmpty ? null : _hsnCodeController.text.trim(),
        unit: _unitController.text.trim().isEmpty ? null : _unitController.text.trim(),
        taxPercent: _taxPercentController.text.trim().isEmpty ? null : double.parse(_taxPercentController.text.trim()),
      );

      bool success;
      if (widget.isEdit) {
        success = await _productController.updateProduct(product);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        success = await _productController.addProduct(product);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item added successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (success && mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_productController.error.value.isNotEmpty 
                ? _productController.error.value 
                : 'Failed to save item'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
              title: widget.isEdit ? 'Edit Product' : 'Add New Product',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Information Section
                      _buildSectionHeader('Product Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _nameController,
                        label: 'Product Name',
                        hint: 'Enter product name',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter product name';
                          }
                          
                          // Check for duplicate names
                          final isDuplicate = _productController.isDuplicateName(
                            value.trim(), 
                            excludeId: widget.isEdit ? widget.item?.id : null
                          );
                          if (isDuplicate) {
                            return 'An item with this name already exists';
                          }
                          
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _rateController,
                        label: 'Rate',
                        hint: '0.00',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter rate';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter valid rate';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _descriptionController,
                        label: 'Description',
                        hint: 'Enter product description (optional)',
                        maxLines: 3,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _hsnCodeController,
                              label: 'HSN Code',
                              hint: 'Enter HSN code (optional)',
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppInput(
                              controller: _unitController,
                              label: 'Unit',
                              hint: 'e.g., pcs, kg, m',
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _taxPercentController,
                              label: 'Tax %',
                              hint: '0.00',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final tax = double.tryParse(value);
                                  if (tax == null || tax < 0 || tax > 100) {
                                    return 'Enter valid tax (0-100)';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXxl),
                      
                      // Save Button
                      AppButton(
                        text: widget.isEdit ? 'Update Product' : 'Add Product',
                        onPressed: _isLoading ? null : _saveProduct,
                        isLoading: _isLoading,
                        gradient: AppTheme.primaryGradient,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: AppTheme.fontSizeLg,
        fontWeight: AppTheme.fontWeightSemiBold,
        color: AppTheme.getTextColor(context),
      ),
    );
  }
}
