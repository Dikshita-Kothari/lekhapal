import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class AddItemForm extends StatefulWidget {
  final Map<String, dynamic>? item;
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
  final _descriptionController = TextEditingController();
  final _skuController = TextEditingController();
  final _priceController = TextEditingController();
  final _costController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _status = 'active';
  String _taxRate = '10';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.item != null) {
      _nameController.text = widget.item!['name'] ?? '';
      _descriptionController.text = widget.item!['description'] ?? '';
      _skuController.text = widget.item!['sku'] ?? '';
      _priceController.text = widget.item!['price']?.toString() ?? '';
      _costController.text = widget.item!['cost']?.toString() ?? '';
      _quantityController.text = widget.item!['quantity']?.toString() ?? '';
      _unitController.text = widget.item!['unit'] ?? '';
      _categoryController.text = widget.item!['category'] ?? '';
      _notesController.text = widget.item!['notes'] ?? '';
      _status = widget.item!['status'] ?? 'active';
      _taxRate = widget.item!['taxRate']?.toString() ?? '10';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.isEdit ? 'Item updated successfully!' : 'Item added successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );

    Navigator.pop(context, {
      'name': _nameController.text,
      'description': _descriptionController.text,
      'sku': _skuController.text,
      'price': double.tryParse(_priceController.text) ?? 0.0,
      'cost': double.tryParse(_costController.text) ?? 0.0,
      'quantity': int.tryParse(_quantityController.text) ?? 0,
      'unit': _unitController.text,
      'category': _categoryController.text,
      'notes': _notesController.text,
      'status': _status,
      'taxRate': double.tryParse(_taxRate) ?? 10.0,
    });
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
              title: widget.isEdit ? 'Edit Item' : 'Add New Item',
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
                      // Basic Information Section
                      _buildSectionHeader('Basic Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _nameController,
                        label: 'Item Name',
                        hint: 'Enter item name',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter item name';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _descriptionController,
                        label: 'Description',
                        hint: 'Enter item description',
                        maxLines: 3,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _skuController,
                        label: 'SKU',
                        hint: 'Enter SKU code',
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _categoryController,
                        label: 'Category',
                        hint: 'Enter item category',
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppDropdown<String>(
                        label: 'Status',
                        value: _status,
                        items: const [
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                          DropdownMenuItem(value: 'discontinued', child: Text('Discontinued')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _status = value ?? 'active';
                          });
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Pricing Information Section
                      _buildSectionHeader('Pricing Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _priceController,
                              label: 'Selling Price',
                              hint: '0.00',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter price';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter valid price';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppInput(
                              controller: _costController,
                              label: 'Cost Price',
                              hint: '0.00',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppDropdown<String>(
                        label: 'Tax Rate',
                        value: _taxRate,
                        items: const [
                          DropdownMenuItem(value: '0', child: Text('0% - Tax Exempt')),
                          DropdownMenuItem(value: '5', child: Text('5% - Reduced Rate')),
                          DropdownMenuItem(value: '10', child: Text('10% - Standard Rate')),
                          DropdownMenuItem(value: '18', child: Text('18% - Higher Rate')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _taxRate = value ?? '10';
                          });
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Inventory Information Section
                      _buildSectionHeader('Inventory Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _quantityController,
                              label: 'Quantity',
                              hint: '0',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter quantity';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Please enter valid quantity';
                                }
                                return null;
                              },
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
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Additional Information Section
                      _buildSectionHeader('Additional Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _notesController,
                        label: 'Notes',
                        hint: 'Enter any additional notes',
                        maxLines: 3,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXxl),
                      
                      // Save Button
                      AppButton(
                        text: widget.isEdit ? 'Update Item' : 'Add Item',
                        onPressed: _isLoading ? null : _saveItem,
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
