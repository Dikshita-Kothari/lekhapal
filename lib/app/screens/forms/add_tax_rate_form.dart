import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class AddTaxRateForm extends StatefulWidget {
  final Map<String, dynamic>? taxRate;
  final bool isEdit;

  const AddTaxRateForm({
    Key? key,
    this.taxRate,
    this.isEdit = false,
  }) : super(key: key);

  @override
  State<AddTaxRateForm> createState() => _AddTaxRateFormState();
}

class _AddTaxRateFormState extends State<AddTaxRateForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _rateController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _type = 'percentage';
  String _status = 'active';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.taxRate != null) {
      _nameController.text = widget.taxRate!['name'] ?? '';
      _descriptionController.text = widget.taxRate!['description'] ?? '';
      _rateController.text = widget.taxRate!['rate']?.toString() ?? '';
      _notesController.text = widget.taxRate!['notes'] ?? '';
      _type = widget.taxRate!['type'] ?? 'percentage';
      _status = widget.taxRate!['status'] ?? 'active';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _rateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _saveTaxRate() async {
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
        content: Text(widget.isEdit ? 'Tax rate updated successfully!' : 'Tax rate added successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );

    Navigator.pop(context, {
      'name': _nameController.text,
      'description': _descriptionController.text,
      'rate': double.tryParse(_rateController.text) ?? 0.0,
      'type': _type,
      'status': _status,
      'notes': _notesController.text,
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
              title: widget.isEdit ? 'Edit Tax Rate' : 'Add New Tax Rate',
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
                      // Tax Rate Information Section
                      _buildSectionHeader('Tax Rate Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _nameController,
                        label: 'Tax Rate Name',
                        hint: 'e.g., GST, VAT, Service Tax',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter tax rate name';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _descriptionController,
                        label: 'Description',
                        hint: 'Enter description for this tax rate',
                        maxLines: 2,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: AppInput(
                              controller: _rateController,
                              label: 'Rate',
                              hint: _type == 'percentage' ? '10.00' : '5.00',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter rate';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter valid rate';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Type',
                              value: _type,
                              items: const [
                                DropdownMenuItem(value: 'percentage', child: Text('Percentage (%)')),
                                DropdownMenuItem(value: 'fixed', child: Text('Fixed Amount')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _type = value ?? 'percentage';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppDropdown<String>(
                        label: 'Status',
                        value: _status,
                        items: const [
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _status = value ?? 'active';
                          });
                        },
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
                      
                      // Preview Section
                      _buildSectionHeader('Preview'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTheme.spacingLg),
                        decoration: BoxDecoration(
                          color: AppTheme.getCardColor(context),
                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                          border: Border.all(color: AppTheme.getBorderColor(context)),
                          boxShadow: [AppTheme.getShadow(context)],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _nameController.text.isEmpty ? 'Tax Rate Name' : _nameController.text,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeMd,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingXs),
                            Text(
                              _descriptionController.text.isEmpty 
                                  ? 'Description will appear here' 
                                  : _descriptionController.text,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeSm,
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingSm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Rate:',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeSm,
                                    color: AppTheme.getSecondaryTextColor(context),
                                  ),
                                ),
                                Text(
                                  _rateController.text.isEmpty 
                                      ? '0.00' 
                                      : '${_rateController.text}${_type == 'percentage' ? '%' : ''}',
                                  style: const TextStyle(
                                    fontSize: AppTheme.fontSizeLg,
                                    fontWeight: AppTheme.fontWeightBold,
                                    color: AppTheme.taxStart,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXxl),
                      
                      // Save Button
                      AppButton(
                        text: widget.isEdit ? 'Update Tax Rate' : 'Add Tax Rate',
                        onPressed: _isLoading ? null : _saveTaxRate,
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
