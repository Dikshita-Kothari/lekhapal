import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class AddTransportForm extends StatefulWidget {
  final Map<String, dynamic>? transport;
  final bool isEdit;

  const AddTransportForm({
    Key? key,
    this.transport,
    this.isEdit = false,
  }) : super(key: key);

  @override
  State<AddTransportForm> createState() => _AddTransportFormState();
}

class _AddTransportFormState extends State<AddTransportForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _capacityController = TextEditingController();
  final _driverNameController = TextEditingController();
  final _driverPhoneController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _insuranceNumberController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _status = 'active';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.transport != null) {
      _nameController.text = widget.transport!['name'] ?? '';
      _typeController.text = widget.transport!['type'] ?? '';
      _capacityController.text = widget.transport!['capacity'] ?? '';
      _driverNameController.text = widget.transport!['driverName'] ?? '';
      _driverPhoneController.text = widget.transport!['driverPhone'] ?? '';
      _licensePlateController.text = widget.transport!['licensePlate'] ?? '';
      _registrationNumberController.text = widget.transport!['registrationNumber'] ?? '';
      _insuranceNumberController.text = widget.transport!['insuranceNumber'] ?? '';
      _notesController.text = widget.transport!['notes'] ?? '';
      _status = widget.transport!['status'] ?? 'active';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _capacityController.dispose();
    _driverNameController.dispose();
    _driverPhoneController.dispose();
    _licensePlateController.dispose();
    _registrationNumberController.dispose();
    _insuranceNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _saveTransport() async {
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
        content: Text(widget.isEdit ? 'Transport updated successfully!' : 'Transport added successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );

    Navigator.pop(context, {
      'name': _nameController.text,
      'type': _typeController.text,
      'capacity': _capacityController.text,
      'driverName': _driverNameController.text,
      'driverPhone': _driverPhoneController.text,
      'licensePlate': _licensePlateController.text,
      'registrationNumber': _registrationNumberController.text,
      'insuranceNumber': _insuranceNumberController.text,
      'notes': _notesController.text,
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
              title: widget.isEdit ? 'Edit Transport' : 'Add New Transport',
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
                      // Transport Information Section
                      _buildSectionHeader('Transport Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _nameController,
                        label: 'Transport Name',
                        hint: 'Enter transport name',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter transport name';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _typeController,
                        label: 'Transport Type',
                        hint: 'e.g., Truck, Van, Ship, Plane',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter transport type';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _capacityController,
                        label: 'Capacity',
                        hint: 'e.g., 1000 kg, 50 passengers',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter capacity';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppDropdown<String>(
                        label: 'Status',
                        value: _status,
                        items: const [
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(value: 'maintenance', child: Text('Under Maintenance')),
                          DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _status = value ?? 'active';
                          });
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Driver Information Section
                      _buildSectionHeader('Driver Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _driverNameController,
                        label: 'Driver Name',
                        hint: 'Enter driver name',
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _driverPhoneController,
                        label: 'Driver Phone',
                        hint: 'Enter driver phone number',
                        keyboardType: TextInputType.phone,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Registration Information Section
                      _buildSectionHeader('Registration Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _licensePlateController,
                        label: 'License Plate',
                        hint: 'Enter license plate number',
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _registrationNumberController,
                        label: 'Registration Number',
                        hint: 'Enter registration number',
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _insuranceNumberController,
                        label: 'Insurance Number',
                        hint: 'Enter insurance number',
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
                        text: widget.isEdit ? 'Update Transport' : 'Add Transport',
                        onPressed: _isLoading ? null : _saveTransport,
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
