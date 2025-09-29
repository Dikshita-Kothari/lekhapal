import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/providers/theme_provider.dart';
import '../../components/app_button.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_dropdown.dart';
import '../../theme/app_theme.dart';
import '../../controllers/client_controller.dart';
import '../../models/client.dart';

class AddClientForm extends StatefulWidget {
  final Client? client;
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
  final _mobileNoController = TextEditingController();
  final _addressController = TextEditingController();
  final _gstNoController = TextEditingController();
  final _stateController = TextEditingController();
  
  bool _isLoading = false;
  late final ClientController _clientController;

  @override
  void initState() {
    super.initState();
    _clientController = Get.find<ClientController>();
    
    if (widget.isEdit && widget.client != null) {
      _nameController.text = widget.client!.name;
      _emailController.text = widget.client!.email ?? '';
      _mobileNoController.text = widget.client!.mobileNo ?? '';
      _addressController.text = widget.client!.address ?? '';
      _gstNoController.text = widget.client!.gstNo ?? '';
      _stateController.text = widget.client!.state ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileNoController.dispose();
    _addressController.dispose();
    _gstNoController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final client = Client(
        id: widget.isEdit ? widget.client!.id : null,
        name: _nameController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        mobileNo: _mobileNoController.text.trim().isEmpty ? null : _mobileNoController.text.trim(),
        address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        gstNo: _gstNoController.text.trim().isEmpty ? null : _gstNoController.text.trim(),
        state: _stateController.text.trim().isEmpty ? null : _stateController.text.trim(),
      );

      bool success;
      if (widget.isEdit) {
        success = await _clientController.updateClient(client);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Client updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        success = await _clientController.addClient(client);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Client added successfully'),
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
            content: Text(_clientController.error.value.isNotEmpty 
                ? _clientController.error.value 
                : 'Failed to save client'),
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
                      _buildSectionHeader('Client Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _nameController,
                        label: 'Client Name',
                        hint: 'Enter client name',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter client name';
                          }
                          
                          // Check for duplicate names
                          final isDuplicate = _clientController.isDuplicateName(
                            value.trim(), 
                            excludeId: widget.isEdit ? widget.client?.id : null
                          );
                          if (isDuplicate) {
                            return 'A client with this name already exists';
                          }
                          
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _emailController,
                        label: 'Email Address',
                        hint: 'Enter email address (optional)',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                              return 'Please enter a valid email address';
                            }
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _mobileNoController,
                        label: 'Mobile Number',
                        hint: 'Enter mobile number (optional)',
                        keyboardType: TextInputType.phone,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _addressController,
                        label: 'Address',
                        hint: 'Enter complete address (optional)',
                        maxLines: 3,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _gstNoController,
                              label: 'GST Number',
                              hint: 'Enter GST number (optional)',
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppInput(
                              controller: _stateController,
                              label: 'State',
                              hint: 'Enter state (optional)',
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
