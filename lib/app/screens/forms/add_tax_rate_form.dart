import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../components/app_dropdown.dart' as dropdown;
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/tax_rate_controller.dart';
import '../../models/tax_rate.dart';

class AddTaxRateForm extends StatefulWidget {
  final TaxRate? taxRate;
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
  late final TaxRateController _taxRateController;

  @override
  void initState() {
    super.initState();
    _taxRateController = Get.find<TaxRateController>();
    
    if (widget.isEdit && widget.taxRate != null) {
      _nameController.text = widget.taxRate!.name;
      _descriptionController.text = widget.taxRate!.description ?? '';
      _rateController.text = widget.taxRate!.rate.toString();
      _notesController.text = widget.taxRate!.notes ?? '';
      _type = widget.taxRate!.type;
      _status = widget.taxRate!.status;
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

  void _saveTaxRate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final taxRate = TaxRate(
        id: widget.isEdit ? widget.taxRate!.id : null,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        rate: double.parse(_rateController.text.trim()),
        type: _type,
        status: _status,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      bool success;
      if (widget.isEdit) {
        success = await _taxRateController.updateTaxRate(taxRate);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tax rate updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        success = await _taxRateController.addTaxRate(taxRate);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tax rate added successfully'),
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
            content: Text(_taxRateController.error.value.isNotEmpty 
                ? _taxRateController.error.value 
                : 'Failed to save tax rate'),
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
                      
                      AppInput(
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
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      dropdown.AppDropdown<String>(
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
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      dropdown.AppDropdown<String>(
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
