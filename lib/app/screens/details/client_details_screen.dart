import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/client_controller.dart';
import '../../models/client.dart';

class ClientDetailsScreen extends StatefulWidget {
  final Client client;

  const ClientDetailsScreen({
    Key? key,
    required this.client,
  }) : super(key: key);

  @override
  State<ClientDetailsScreen> createState() => _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends State<ClientDetailsScreen> {
  late ClientController _clientController;

  @override
  void initState() {
    super.initState();
    _clientController = Get.find<ClientController>();
  }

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
        _clientController.refresh();
        // Stay on details screen to show updated data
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
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await _clientController.deleteClientSafe(widget.client.id!);
                if (success) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Client deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.of(context).pop(); // Go back to list
                  }
                } else {
                  // Show error message if deletion failed
                  if (mounted && _clientController.error.value.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_clientController.error.value),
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

  Client? get _currentClient {
    return _clientController.clients.firstWhereOrNull((c) => c.id == widget.client.id);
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
              child: Obx(() {
                final currentClient = _currentClient;
                if (currentClient == null) {
                  return const Center(
                    child: Text('Client not found'),
                  );
                }
                
                return SingleChildScrollView(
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
                                currentClient.name.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: AppTheme.fontWeightBold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingLg),
                            Text(
                              currentClient.name,
                              style: const TextStyle(
                                fontSize: AppTheme.fontSizeXl,
                                fontWeight: AppTheme.fontWeightBold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppTheme.spacingXs),
                            Text(
                              currentClient.email ?? 'No email provided',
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
                                color: Colors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                border: Border.all(
                                  color: Colors.green,
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeXs,
                                  fontWeight: AppTheme.fontWeightSemiBold,
                                  color: Colors.green,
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
                          _buildInfoRow('Name', currentClient.name),
                          _buildInfoRow('Email', currentClient.email ?? 'Not provided'),
                          _buildInfoRow('Mobile No', currentClient.mobileNo ?? 'Not provided'),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Business Information
                      _buildSectionCard(
                        'Business Information',
                        [
                          _buildInfoRow('GST No', currentClient.gstNo ?? 'Not provided'),
                          _buildInfoRow('State', currentClient.state ?? 'Not provided'),
                          _buildInfoRow('Address', currentClient.address ?? 'Not provided'),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Additional Information
                      _buildSectionCard(
                        'Additional Information',
                        [
                          _buildInfoRow('Created At', _formatDate(currentClient.createdAt)),
                          _buildInfoRow('Updated At', _formatDate(currentClient.updatedAt)),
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
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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
