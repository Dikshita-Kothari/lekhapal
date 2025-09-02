import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class ClientDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> client;

  const ClientDetailsScreen({
    Key? key,
    required this.client,
  }) : super(key: key);

  @override
  State<ClientDetailsScreen> createState() => _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends State<ClientDetailsScreen> {
  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _editClient() {
    Navigator.pushNamed(
      context,
      '/add-client',
      arguments: {'client': widget.client, 'isEdit': true},
    ).then((result) {
      if (result != null) {
        setState(() {
          // Update client data if edited
        });
      }
    });
  }

  void _deleteClient() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Client'),
          content: const Text('Are you sure you want to delete this client? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Client deleted successfully'),
                    backgroundColor: AppTheme.warningStart,
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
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
              title: 'Client Details',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Client Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacingXxl),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                        boxShadow: [AppTheme.getShadow(context)],
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: Text(
                              widget.client['name']?.substring(0, 1).toUpperCase() ?? 'C',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: AppTheme.fontWeightBold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingLg),
                          Text(
                            widget.client['name'] ?? 'Unknown Client',
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeXl,
                              fontWeight: AppTheme.fontWeightBold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            widget.client['email'] ?? '',
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeMd,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.spacingSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacingLg,
                              vertical: AppTheme.spacingXs,
                            ),
                            decoration: BoxDecoration(
                              color: widget.client['status'] == 'active' 
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                              border: Border.all(
                                color: widget.client['status'] == 'active' 
                                    ? Colors.green
                                    : Colors.red,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              widget.client['status']?.toUpperCase() ?? 'UNKNOWN',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXs,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: widget.client['status'] == 'active' 
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                    
                    // Contact Information
                    _buildSectionCard(
                      'Contact Information',
                      [
                        _buildInfoRow('Email', widget.client['email'] ?? 'Not provided'),
                        _buildInfoRow('Phone', widget.client['phone'] ?? 'Not provided'),
                        _buildInfoRow('Company', widget.client['company'] ?? 'Not provided'),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Address Information
                    _buildSectionCard(
                      'Address Information',
                      [
                        _buildInfoRow('Address', widget.client['address'] ?? 'Not provided'),
                        _buildInfoRow('City', widget.client['city'] ?? 'Not provided'),
                        _buildInfoRow('State', widget.client['state'] ?? 'Not provided'),
                        _buildInfoRow('ZIP Code', widget.client['zip'] ?? 'Not provided'),
                        _buildInfoRow('Country', widget.client['country'] ?? 'Not provided'),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Edit Client',
                            onPressed: _editClient,
                            gradient: AppTheme.primaryGradient,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingLg),
                        Expanded(
                          child: AppButton(
                            text: 'Delete',
                            onPressed: _deleteClient,
                            gradient: AppTheme.secondaryGradient,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingXxl),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppTheme.fontSizeLg,
              fontWeight: AppTheme.fontWeightSemiBold,
              color: AppTheme.getTextColor(context),
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSm,
                fontWeight: AppTheme.fontWeightMedium,
                color: AppTheme.getSecondaryTextColor(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSm,
                color: AppTheme.getTextColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
