import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../components/app_input.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class TaxDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> taxData;

  const TaxDetailsScreen({
    Key? key,
    required this.taxData,
  }) : super(key: key);

  @override
  State<TaxDetailsScreen> createState() => _TaxDetailsScreenState();
}

class _TaxDetailsScreenState extends State<TaxDetailsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _percentageController;
  late TextEditingController _effectiveDateController;
  late TextEditingController _expiryDateController;

  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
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
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Initialize controllers with current data
    _nameController = TextEditingController(text: widget.taxData['name'] ?? '');
    _descriptionController = TextEditingController(text: widget.taxData['description'] ?? '');
    _percentageController = TextEditingController(text: widget.taxData['percentage'] ?? '');
    _effectiveDateController = TextEditingController(text: widget.taxData['effectiveDate'] ?? '');
    _expiryDateController = TextEditingController(text: widget.taxData['expiryDate'] ?? '');
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _percentageController.dispose();
    _effectiveDateController.dispose();
    _expiryDateController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveChanges() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _isEditing = false;
    });

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tax rate updated successfully'),
          backgroundColor: AppTheme.successStart,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      // Reset controllers to original values
      _nameController.text = widget.taxData['name'] ?? '';
      _descriptionController.text = widget.taxData['description'] ?? '';
      _percentageController.text = widget.taxData['percentage'] ?? '';
      _effectiveDateController.text = widget.taxData['effectiveDate'] ?? '';
      _expiryDateController.text = widget.taxData['expiryDate'] ?? '';
    });
  }

  void _deleteTaxRate() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          ),
          title: Text(
            'Delete Tax Rate',
            style: TextStyle(
              color: AppTheme.getTextColor(context),
              fontSize: AppTheme.fontSizeLg,
              fontWeight: AppTheme.fontWeightSemiBold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${widget.taxData['name']}"? This action cannot be undone.',
            style: TextStyle(
              color: AppTheme.getSecondaryTextColor(context),
              fontSize: AppTheme.fontSizeMd,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppTheme.getSecondaryTextColor(context),
                  fontSize: AppTheme.fontSizeMd,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to tax settings
                // Show success message
                                 ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(
                     content: const Text('Tax rate deleted successfully'),
                     backgroundColor: AppTheme.statusOverdueText,
                     behavior: SnackBarBehavior.floating,
                   ),
                 );
              },
                             child: Text(
                 'Delete',
                 style: TextStyle(
                   color: AppTheme.statusOverdueText,
                   fontSize: AppTheme.fontSizeMd,
                   fontWeight: AppTheme.fontWeightSemiBold,
                 ),
               ),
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
              title: 'Tax Details',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(_slideAnimation),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spacingXl),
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
                          padding: const EdgeInsets.all(AppTheme.spacingXxl),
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
                                  if (!_isEditing)
                                    IconButton(
                                      onPressed: _toggleEdit,
                                      icon: Icon(
                                        Icons.edit,
                                        color: AppTheme.primaryStart,
                                        size: AppTheme.iconSizeMedium,
                                      ),
                                      tooltip: 'Edit',
                                    ),
                                ],
                              ),
                              
                              const SizedBox(height: AppTheme.spacingXl),
                              
                              // Tax Rate Form
                              if (_isEditing) ...[
                                // Name Field
                                AppInput(
                                  label: 'Tax Name',
                                  controller: _nameController,
                                  hint: 'Enter tax name',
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
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Effective Date Field
                                AppInput(
                                  label: 'Effective Date',
                                  controller: _effectiveDateController,
                                  hint: 'Enter effective date',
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
                              ] else ...[
                                // Display Mode
                                _DetailRow(
                                  label: 'Tax Name',
                                  value: widget.taxData['name'] ?? 'N/A',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _DetailRow(
                                  label: 'Description',
                                  value: widget.taxData['description'] ?? 'N/A',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _DetailRow(
                                  label: 'Tax Percentage',
                                  value: widget.taxData['percentage'] ?? 'N/A',
                                  valueColor: AppTheme.taxStart,
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _DetailRow(
                                  label: 'Effective Date',
                                  value: widget.taxData['effectiveDate'] ?? 'N/A',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _DetailRow(
                                  label: 'Expiry Date',
                                  value: widget.taxData['expiryDate'] ?? 'No expiry',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _DetailRow(
                                  label: 'Status',
                                  value: widget.taxData['status'] ?? 'Active',
                                  valueColor: AppTheme.successStart,
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Usage Statistics
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.getCardColor(context),
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            border: Border.all(color: AppTheme.getBorderColor(context)),
                            boxShadow: [AppTheme.getShadow(context)],
                          ),
                          padding: const EdgeInsets.all(AppTheme.spacingXxl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Usage Statistics',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeLg,
                                  fontWeight: AppTheme.fontWeightSemiBold,
                                  color: AppTheme.getTextColor(context),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingXl),
                              
                              GridView.count(
                                crossAxisCount: 2,
                                crossAxisSpacing: AppTheme.spacingLg,
                                mainAxisSpacing: AppTheme.spacingLg,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                childAspectRatio: 1.2,
                                children: [
                                  _StatCard(
                                    value: widget.taxData['totalInvoices']?.toString() ?? '0',
                                    label: 'Total Invoices',
                                    icon: Icons.receipt,
                                  ),
                                  _StatCard(
                                    value: widget.taxData['totalAmount']?.toString() ?? '₹0',
                                    label: 'Total Amount',
                                    icon: Icons.currency_rupee,
                                  ),
                                  _StatCard(
                                    value: widget.taxData['totalTax']?.toString() ?? '₹0',
                                    label: 'Total Tax',
                                    icon: Icons.calculate,
                                  ),
                                  _StatCard(
                                    value: widget.taxData['lastUsed']?.toString() ?? 'Never',
                                    label: 'Last Used',
                                    icon: Icons.schedule,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Delete Button
                        if (!_isEditing)
                          SizedBox(
                            width: double.infinity,
                            child: AppButton(
                              text: 'Delete Tax Rate',
                              onPressed: _deleteTaxRate,
                              type: AppButtonType.danger,
                              icon: const Icon(Icons.delete, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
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

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatCard({
    Key? key,
    required this.value,
    required this.label,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppTheme.primaryStart,
            size: AppTheme.iconSizeLarge,
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppTheme.fontSizeLg,
                fontWeight: AppTheme.fontWeightBold,
                color: AppTheme.getTextColor(context),
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeXs,
                color: AppTheme.getSecondaryTextColor(context),
                fontWeight: AppTheme.fontWeightMedium,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
