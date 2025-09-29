import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../components/app_input.dart';
import '../../components/app_dropdown.dart' as dropdown;
import '../../components/status_chip.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/tax_rate_controller.dart';
import '../../models/tax_rate.dart';

class TaxDetailsScreen extends StatefulWidget {
  final TaxRate taxRate;

  const TaxDetailsScreen({
    Key? key,
    required this.taxRate,
  }) : super(key: key);

  @override
  State<TaxDetailsScreen> createState() => _TaxDetailsScreenState();
}

class _TaxDetailsScreenState extends State<TaxDetailsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late final TaxRateController _taxRateController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _percentageController;
  late TextEditingController _expiryDateController;
  late TextEditingController _notesController;
  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  bool _isLoading = false;
  String? _selectedType;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _taxRateController = Get.find<TaxRateController>();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _slideAnimation = Tween<double>(
      begin: 30.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Initialize controllers with current data
    _nameController = TextEditingController(text: widget.taxRate.name);
    _descriptionController = TextEditingController(text: widget.taxRate.description ?? '');
    _percentageController = TextEditingController(text: widget.taxRate.rate.toString());
    _expiryDateController = TextEditingController(text: '');
    _notesController = TextEditingController(text: widget.taxRate.notes ?? '');
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _percentageController.dispose();
    _expiryDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Create updated tax rate
      final updatedTaxRate = TaxRate(
        id: widget.taxRate.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        rate: double.parse(_percentageController.text),
        type: _selectedType ?? widget.taxRate.type, // Keep original type
        status: _selectedStatus ?? widget.taxRate.status, // Keep original status
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: widget.taxRate.createdAt,
        updatedAt: DateTime.now(),
      );

      // Update in database
      final success = await _taxRateController.updateTaxRate(updatedTaxRate);
      
      if (success) {
        setState(() {
          _isLoading = false;
          _isEditing = false;
        });

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tax rate updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update tax rate'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      // Reset controllers to original values
      _nameController.text = widget.taxRate.name;
      _descriptionController.text = widget.taxRate.description ?? '';
      _percentageController.text = widget.taxRate.rate.toString();
      _expiryDateController.text = '';
      _notesController.text = widget.taxRate.notes ?? '';
      _selectedType = null;
      _selectedStatus = null;
    });
  }

  void _deleteTaxRate() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Tax Rate'),
          content: const Text('Are you sure you want to delete this tax rate? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await _taxRateController.deleteTaxRateSafe(widget.taxRate.id!);
                if (success) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tax rate deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.of(context).pop(); // Go back to list
                  }
                } else {
                  // Show error message if deletion failed
                  if (mounted && _taxRateController.error.value.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_taxRateController.error.value),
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

  // Get current tax rate data from controller (reactive)
  TaxRate get _currentTaxRate {
    return _taxRateController.getTaxRateById(widget.taxRate.id!) ?? widget.taxRate;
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
              title: 'Tax Details',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
              onBackPressed: _isEditing ? _cancelEdit : null,
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  child: Column(
                    children: [
                      // Tax Rate Details Card
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.getCardColor(context),
                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                          border: Border.all(color: AppTheme.getBorderColor(context)),
                          boxShadow: [AppTheme.getShadow(context)],
                        ),
                        padding: const EdgeInsets.all(AppTheme.spacingLg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with Edit Button
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Tax Rate Details',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeLg,
                                      fontWeight: AppTheme.fontWeightSemiBold,
                                      color: AppTheme.getTextColor(context),
                                    ),
                                  ),
                                ),
                                // if (!_isEditing)
                                //   IconButton(
                                //     onPressed: _toggleEdit,
                                //     icon: Icon(
                                //       Icons.edit,
                                //       color: AppTheme.primaryStart,
                                //       size: AppTheme.iconSizeMedium,
                                //     ),
                                //     tooltip: 'Edit',
                                //   ),
                              ],
                            ),

                            const SizedBox(height: AppTheme.spacingXl),

                            // Tax Rate Form
                            if (_isEditing) ...[
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    // Name Field
                                    AppInput(
                                      label: 'Tax Name',
                                      controller: _nameController,
                                      hint: 'Enter tax name',
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter tax name';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: AppTheme.spacingLg),

                                    // Description Field
                                    AppInput(
                                      label: 'Description',
                                      controller: _descriptionController,
                                      hint: 'Enter tax description',
                                    ),

                                    const SizedBox(height: AppTheme.spacingLg),

                                    // Percentage Field
                                    AppInput(
                                      label: 'Tax Percentage',
                                      controller: _percentageController,
                                      hint: 'Enter percentage (e.g., 10%)',
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter tax percentage';
                                        }
                                        try {
                                          double.parse(value);
                                        } catch (e) {
                                          return 'Invalid percentage';
                                        }
                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: AppTheme.spacingLg),

                                    // Type Field
                                    DropdownButtonFormField<String>(
                                      decoration: InputDecoration(
                                        labelText: 'Type',
                                        filled: true,
                                        fillColor: AppTheme.getCardColor(context),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                          borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                          borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                          borderSide: const BorderSide(color: AppTheme.primaryStart, width: 2),
                                        ),
                                      ),
                                      value: _selectedType ?? widget.taxRate.type,
                                      items: const [
                                        DropdownMenuItem(value: 'percentage', child: Text('Percentage (%)')),
                                        DropdownMenuItem(value: 'fixed', child: Text('Fixed Amount')),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedType = value;
                                        });
                                      },
                                      isExpanded: true,
                                    ),

                                    const SizedBox(height: AppTheme.spacingLg),

                                    // Status Field
                                    DropdownButtonFormField<String>(
                                      decoration: InputDecoration(
                                        labelText: 'Status',
                                        filled: true,
                                        fillColor: AppTheme.getCardColor(context),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                          borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                          borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                          borderSide: const BorderSide(color: AppTheme.primaryStart, width: 2),
                                        ),
                                      ),
                                      value: _selectedStatus ?? widget.taxRate.status,
                                      items: const [
                                        DropdownMenuItem(value: 'active', child: Text('Active')),
                                        DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedStatus = value;
                                        });
                                      },
                                      isExpanded: true,
                                    ),

                                    const SizedBox(height: AppTheme.spacingLg),

                                    // Notes Field
                                    AppInput(
                                      label: 'Notes',
                                      controller: _notesController,
                                      hint: 'Enter additional notes (optional)',
                                      maxLines: 3,
                                    ),

                                    const SizedBox(height: AppTheme.spacingLg),

                                    // Expiry Date Field
                                    AppInput(
                                      label: 'Expiry Date',
                                      controller: _expiryDateController,
                                      hint: 'Enter expiry date (optional)',
                                    ),

                                    const SizedBox(height: AppTheme.spacingXl),

                                    // Action Buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          child: AppButton(
                                            text: 'Cancel',
                                            onPressed: _cancelEdit,
                                            type: AppButtonType.secondary,
                                          ),
                                        ),
                                        const SizedBox(width: AppTheme.spacingLg),
                                        Expanded(
                                          child: AppButton(
                                            text: _isLoading ? 'Saving...' : 'Save Changes',
                                            onPressed: _isLoading ? null : _saveChanges,
                                            gradient: AppTheme.primaryGradient,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Display Mode
                              _DetailRow(
                                label: 'Tax Name',
                                value: _currentTaxRate.name,
                              ),

                              const SizedBox(height: AppTheme.spacingMd),

                              _DetailRow(
                                label: 'Description',
                                value: _currentTaxRate.description ?? 'N/A',
                              ),

                              const SizedBox(height: AppTheme.spacingMd),

                              _DetailRow(
                                label: 'Tax Percentage',
                                value: _currentTaxRate.rate.toString(),
                                valueColor: AppTheme.taxStart,
                              ),

                              const SizedBox(height: AppTheme.spacingMd),

                              _DetailRow(
                                label: 'Status',
                                value: _currentTaxRate.status,
                                valueColor: _currentTaxRate.status == 'active' ? AppTheme.successStart : Colors.grey,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacingXl),

                      // Type and Notes Section - Only show in view mode
                      if (!_isEditing)
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.getCardColor(context),
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            border: Border.all(color: AppTheme.getBorderColor(context)),
                            boxShadow: [AppTheme.getShadow(context)],
                          ),
                          padding: const EdgeInsets.all(AppTheme.spacingLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Additional Information',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeLg,
                                  fontWeight: AppTheme.fontWeightSemiBold,
                                  color: AppTheme.getTextColor(context),
                                ),
                              ),

                              const SizedBox(height: AppTheme.spacingXl),

                              _DetailRow(
                                label: 'Type',
                                value: _currentTaxRate.type == 'percentage' ? 'Percentage (%)' : 'Fixed Amount',
                              ),

                              const SizedBox(height: AppTheme.spacingMd),

                              _DetailRow(
                                label: 'Notes',
                                value: _currentTaxRate.notes ?? 'No notes',
                              ),
                            ],
                          ),
                        ),
                      if (!_isEditing) ...[
                        const SizedBox(height: AppTheme.spacingXl),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: 'Edit Tax Rate',
                                onPressed: _toggleEdit,
                                type: AppButtonType.primary,
                                icon: const Icon(Icons.edit, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingLg),
                            Expanded(
                              child: AppButton(
                                text: 'Delete',
                                onPressed: _deleteTaxRate,
                                type: AppButtonType.danger,
                                icon: const Icon(Icons.delete, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: AppTheme.spacingXl),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    Key? key,
    required this.label,
    required this.value,
    this.valueColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.getBorderColor(context),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppTheme.fontSizeSm,
              fontWeight: AppTheme.fontWeightMedium,
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(
            value,
            style: TextStyle(
              fontSize: AppTheme.fontSizeMd,
              fontWeight: AppTheme.fontWeightSemiBold,
              color: valueColor ?? AppTheme.getTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
