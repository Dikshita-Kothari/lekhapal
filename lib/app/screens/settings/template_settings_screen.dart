import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/list_item.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/template_controller.dart';
import '../../models/invoice_template.dart';
import '../../models/Invoice.dart';
import '../templates/template_preview_screen.dart';

class TemplateSettingsScreen extends StatefulWidget {
  const TemplateSettingsScreen({Key? key}) : super(key: key);

  @override
  State<TemplateSettingsScreen> createState() => _TemplateSettingsScreenState();
}

class _TemplateSettingsScreenState extends State<TemplateSettingsScreen> {
  late TemplateController _templateController;

  @override
  void initState() {
    super.initState();
    _templateController = Get.find<TemplateController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Invoice Templates',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: Obx(() {
                if (_templateController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('Default Template'),
                      const SizedBox(height: AppTheme.spacingMd),
                      _buildDefaultTemplateSection(),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      _buildSectionHeader('Available Templates'),
                      const SizedBox(height: AppTheme.spacingMd),
                      _buildTemplatesList(),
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

  Widget _buildDefaultTemplateSection() {
    return Obx(() {
      final defaultTemplate = _templateController.defaultTemplate.value;
      
      if (defaultTemplate == null) {
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            border: Border.all(color: AppTheme.getBorderColor(context)),
          ),
          child: Text(
            'No default template set',
            style: TextStyle(
              fontSize: AppTheme.fontSizeMd,
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: BoxDecoration(
          color: AppTheme.getCardColor(context),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          border: Border.all(color: AppTheme.primaryStart, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              ),
              child: const Icon(
                Icons.description,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    defaultTemplate.name,
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeMd,
                      fontWeight: AppTheme.fontWeightSemiBold,
                      color: AppTheme.getTextColor(context),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingXs),
                  Text(
                    defaultTemplate.description,
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSm,
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingXs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingSm,
                      vertical: AppTheme.spacingXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryStart.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                    ),
                    child: Text(
                      'Default',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXs,
                        fontWeight: AppTheme.fontWeightMedium,
                        color: AppTheme.primaryStart,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTemplatesList() {
    return Obx(() {
      final templates = _templateController.templates;
      
      if (templates.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingXl),
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            border: Border.all(color: AppTheme.getBorderColor(context)),
          ),
          child: Column(
            children: [
              Icon(
                Icons.description_outlined,
                size: 48,
                color: AppTheme.getSecondaryTextColor(context),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'No templates available',
                style: TextStyle(
                  fontSize: AppTheme.fontSizeMd,
                  fontWeight: AppTheme.fontWeightMedium,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: templates.map((template) => _buildTemplateCard(template)).toList(),
      );
    });
  }

  Widget _buildTemplateCard(InvoiceTemplate template) {
    final isDefault = template.isDefault;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
      child: ListItem(
        title: template.name,
        subtitle: template.description,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDefault) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingSm,
                  vertical: AppTheme.spacingXs,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.successStart.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                ),
                child: Text(
                  'Default',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeXs,
                    fontWeight: AppTheme.fontWeightMedium,
                    color: AppTheme.successStart,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
            ],
            Icon(
              Icons.chevron_right,
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ],
        ),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: isDefault ? AppTheme.successGradient : AppTheme.secondaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          ),
          child: Icon(
            _getTemplateIcon(template.templateType),
            color: Colors.white,
            size: 24,
          ),
        ),
        onTap: () => _showTemplateOptions(template),
      ),
    );
  }

  IconData _getTemplateIcon(String templateType) {
    switch (templateType) {
      case 'classic':
        return Icons.description;
      case 'modern':
        return Icons.auto_awesome;
      case 'minimal':
        return Icons.minimize;
      case 'corporate':
        return Icons.business;
      default:
        return Icons.description;
    }
  }

  void _showTemplateOptions(InvoiceTemplate template) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.getBorderColor(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              
              Text(
                template.name,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeLg,
                  fontWeight: AppTheme.fontWeightSemiBold,
                  color: AppTheme.getTextColor(context),
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                template.description,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeMd,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXl),
              
              if (!template.isDefault) ...[
                AppButton(
                  text: 'Set as Default',
                  onPressed: () => _setAsDefault(template),
                  gradient: AppTheme.primaryGradient,
                  fullWidth: true,
                ),
                const SizedBox(height: AppTheme.spacingMd),
              ],
              
              AppButton(
                text: 'Preview Template',
                onPressed: () => _previewTemplate(template),
                gradient: AppTheme.secondaryGradient,
                fullWidth: true,
              ),
              
              const SizedBox(height: AppTheme.spacingMd),
              
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _setAsDefault(InvoiceTemplate template) async {
    Navigator.pop(context);
    
    final success = await _templateController.setAsDefault(template.id!);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${template.name} set as default template'),
          backgroundColor: AppTheme.successStart,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to set default template'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _previewTemplate(InvoiceTemplate template) {
    Navigator.pop(context);
    
    // Create a sample invoice for preview
    final sampleInvoice = Invoice(
      id: 1,
      invoiceNo: 'SAMPLE-001',
      clientId: 1,
      transportId: null,
      date: DateTime.now().toString().split(' ')[0],
      dueDate: DateTime.now().add(const Duration(days: 30)).toString().split(' ')[0],
      gst: 18.0,
      total: 1000.0,
      status: 'Draft',
      notes: 'This is a sample invoice for template preview',
      createdAt: DateTime.now().toString(),
      updatedAt: DateTime.now().toString(),
    );
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TemplatePreviewScreen(
          template: template,
          invoice: sampleInvoice,
          showActionButtons: false,
        ),
      ),
    );
  }
}
