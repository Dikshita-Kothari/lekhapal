import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class TransportDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> transport;

  const TransportDetailsScreen({
    Key? key,
    required this.transport,
  }) : super(key: key);

  @override
  State<TransportDetailsScreen> createState() => _TransportDetailsScreenState();
}

class _TransportDetailsScreenState extends State<TransportDetailsScreen> {
  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _editTransport() {
    Navigator.pushNamed(
      context,
      '/add-transport',
      arguments: {'transport': widget.transport, 'isEdit': true},
    ).then((result) {
      if (result != null) {
        setState(() {
          // Update transport data if edited
        });
      }
    });
  }

  void _deleteTransport() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Transport'),
          content: const Text('Are you sure you want to delete this transport? This action cannot be undone.'),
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
                    content: Text('Transport deleted successfully'),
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
              title: 'Transport Details',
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
                    // Transport Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spacingXxl),
                      decoration: BoxDecoration(
                        gradient: AppTheme.successGradient,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                        boxShadow: [AppTheme.getShadow(context)],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                            ),
                            child: const Icon(
                              Icons.local_shipping,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingLg),
                          Text(
                            widget.transport['name'] ?? 'Unknown Transport',
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeXl,
                              fontWeight: AppTheme.fontWeightBold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppTheme.spacingXs),
                          Text(
                            widget.transport['type'] ?? '',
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
                              color: _getStatusColor(widget.transport['status']).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                              border: Border.all(
                                color: _getStatusColor(widget.transport['status']),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              widget.transport['status']?.toUpperCase() ?? 'UNKNOWN',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXs,
                                fontWeight: AppTheme.fontWeightSemiBold,
                                color: _getStatusColor(widget.transport['status']),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXl),
                    
                    // Transport Information
                    _buildSectionCard(
                      'Transport Information',
                      [
                        _buildInfoRow('Name', widget.transport['name'] ?? 'Not provided'),
                        _buildInfoRow('Type', widget.transport['type'] ?? 'Not provided'),
                        _buildInfoRow('Capacity', widget.transport['capacity'] ?? 'Not provided'),
                        _buildInfoRow('Status', widget.transport['status'] ?? 'Not provided'),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Driver Information
                    _buildSectionCard(
                      'Driver Information',
                      [
                        _buildInfoRow('Driver Name', widget.transport['driverName'] ?? 'Not provided'),
                        _buildInfoRow('Driver Phone', widget.transport['driverPhone'] ?? 'Not provided'),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Registration Information
                    _buildSectionCard(
                      'Registration Information',
                      [
                        _buildInfoRow('License Plate', widget.transport['licensePlate'] ?? 'Not provided'),
                        _buildInfoRow('Registration Number', widget.transport['registrationNumber'] ?? 'Not provided'),
                        _buildInfoRow('Insurance Number', widget.transport['insuranceNumber'] ?? 'Not provided'),
                      ],
                    ),
                    
                    if (widget.transport['notes'] != null && widget.transport['notes'].isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Additional Information
                      _buildSectionCard(
                        'Additional Information',
                        [
                          _buildInfoRow('Notes', widget.transport['notes'] ?? 'Not provided'),
                        ],
                      ),
                    ],
                    
                    const SizedBox(height: AppTheme.spacingLg),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Edit Transport',
                            onPressed: _editTransport,
                            gradient: AppTheme.primaryGradient,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingLg),
                        Expanded(
                          child: AppButton(
                            text: 'Delete',
                            onPressed: _deleteTransport,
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

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'maintenance':
        return Colors.orange;
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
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
            width: 120,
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
