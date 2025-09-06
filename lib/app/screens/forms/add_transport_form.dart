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
        id: widget.transport?.id,
        name: _nameController.text.trim(),
        no: _noController.text.trim().isEmpty ? null : _noController.text.trim(),
      );

      bool success;
      if (widget.isEdit) {
        success = await _transportController.updateTransport(transport);
      } else {
        success = await _transportController.addTransport(transport);
      }

      if (success) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save transport: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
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
                              _nameController.text.isEmpty ? 'Transport Name' : _nameController.text,
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeLg,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            if (_noController.text.isNotEmpty) ...[
                              const SizedBox(height: AppTheme.spacingXs),
                              Text(
                                'Vehicle: ${_noController.text}',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeMd,
                                  color: AppTheme.getSecondaryTextColor(context),
                                ),
                              ),
                            ],
                          ],
                        ),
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
