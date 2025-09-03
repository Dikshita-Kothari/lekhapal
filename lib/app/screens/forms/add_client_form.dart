import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class AddClientForm extends StatefulWidget {
  final Map<String, dynamic>? client;
  final bool isEdit;

  const AddClientForm({
    Key? key,
    this.client,
    this.isEdit = false,
  }) : super(key: key);

  @override
  State<AddClientForm> createState() => _AddClientFormState();
}

class _AddClientFormState extends State<AddClientForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _countryController = TextEditingController();
  
  String _status = 'active';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.client != null) {
      _nameController.text = widget.client!['name'] ?? '';
      _emailController.text = widget.client!['email'] ?? '';
      _phoneController.text = widget.client!['phone'] ?? '';
      _companyController.text = widget.client!['company'] ?? '';
      _addressController.text = widget.client!['address'] ?? '';
      _cityController.text = widget.client!['city'] ?? '';
      _stateController.text = widget.client!['state'] ?? '';
      _zipController.text = widget.client!['zip'] ?? '';
      _countryController.text = widget.client!['country'] ?? '';
      _status = widget.client!['status'] ?? 'active';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _saveClient() async {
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
        content: Text(widget.isEdit ? 'Client updated successfully!' : 'Client added successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );

    Navigator.pop(context, {
      'name': _nameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'company': _companyController.text,
      'address': _addressController.text,
      'city': _cityController.text,
      'state': _stateController.text,
      'zip': _zipController.text,
      'country': _countryController.text,
      'status': _status,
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
              title: widget.isEdit ? 'Edit Client' : 'Add New Client',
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
                        label: 'Client Name',
                        hint: 'Enter client name',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter client name';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _emailController,
                        label: 'Email Address',
                        hint: 'Enter email address',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter email address';
                          }
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _phoneController,
                        label: 'Phone Number',
                        hint: 'Enter phone number',
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter phone number';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _companyController,
                        label: 'Company',
                        hint: 'Enter company name',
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
                      
                      // Address Information Section
                      _buildSectionHeader('Address Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _addressController,
                        label: 'Street Address',
                        hint: 'Enter street address',
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _cityController,
                              label: 'City',
                              hint: 'Enter city',
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppInput(
                              controller: _stateController,
                              label: 'State',
                              hint: 'Enter state',
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _zipController,
                              label: 'ZIP Code',
                              hint: 'Enter ZIP code',
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppInput(
                              controller: _countryController,
                              label: 'Country',
                              hint: 'Enter country',
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXxl),
                      
                      // Save Button
                      AppButton(
                        text: widget.isEdit ? 'Update Client' : 'Add Client',
                        onPressed: _isLoading ? null : _saveClient,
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
