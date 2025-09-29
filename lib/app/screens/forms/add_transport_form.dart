import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/providers/theme_provider.dart';
import '../../components/app_button.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../theme/app_theme.dart';
import '../../controllers/transport_controller.dart';
import '../../models/transport.dart';

class AddTransportForm extends StatefulWidget {
  final Transport? transport;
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
  final _noController = TextEditingController();
  
  bool _isLoading = false;
  late final TransportController _transportController;

  @override
  void initState() {
    super.initState();
    _transportController = Get.find<TransportController>();
    
    if (widget.isEdit && widget.transport != null) {
      _nameController.text = widget.transport!.name;
      _noController.text = widget.transport!.no ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noController.dispose();
    super.dispose();
  }

  Future<void> _saveTransport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final transport = Transport(
        id: widget.isEdit ? widget.transport!.id : null,
        name: _nameController.text.trim(),
        no: _noController.text.trim().isEmpty ? null : _noController.text.trim(),
      );

      bool success;
      if (widget.isEdit) {
        success = await _transportController.updateTransport(transport);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transport updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        success = await _transportController.addTransport(transport);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transport added successfully'),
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
            content: Text(_transportController.error.value.isNotEmpty 
                ? _transportController.error.value 
                : 'Failed to save transport'),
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
                        hint: 'Enter transport/company name',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter transport name';
                          }
                          
                          // Check for duplicate names
                          final isDuplicate = _transportController.isDuplicateName(
                            value.trim(), 
                            excludeId: widget.isEdit ? widget.transport?.id : null
                          );
                          if (isDuplicate) {
                            return 'A transport with this name already exists';
                          }
                          
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppInput(
                        controller: _noController,
                        label: 'Vehicle Number',
                        hint: 'Enter vehicle number (optional)',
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
