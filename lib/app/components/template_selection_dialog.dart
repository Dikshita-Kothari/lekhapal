import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import '../controllers/template_controller.dart';
import '../models/invoice_template.dart';
import '../models/Invoice.dart';
import '../services/pdf_service.dart';
import '../screens/templates/template_preview_screen.dart';
import 'app_button.dart';

class TemplateSelectionDialog extends StatefulWidget {
  final Function(InvoiceTemplate) onTemplateSelected;
  final String title;
  final String actionText;
  final Invoice? invoice;

  const TemplateSelectionDialog({
    Key? key,
    required this.onTemplateSelected,
    this.title = 'Select Template',
    this.actionText = 'Continue',
    this.invoice,
  }) : super(key: key);

  @override
  State<TemplateSelectionDialog> createState() => _TemplateSelectionDialogState();
}

class _TemplateSelectionDialogState extends State<TemplateSelectionDialog> {
  late TemplateController _templateController;
  InvoiceTemplate? _selectedTemplate;

  @override
  void initState() {
    super.initState();
    _templateController = Get.find<TemplateController>();
    // Set default template as initially selected
    _selectedTemplate = _templateController.defaultTemplate.value;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        decoration: BoxDecoration(
          color: AppTheme.getCardColor(context),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.borderRadiusLarge),
                  topRight: Radius.circular(AppTheme.borderRadiusLarge),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.palette,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeLg,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: Obx(() {
                if (_templateController.isLoading.value) {
                  return Container(
                    height: 200,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final templates = _templateController.templates;

                if (templates.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(AppTheme.spacingXl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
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
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose a template for your invoice:',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeMd,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      // Template Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppTheme.spacingMd,
                          mainAxisSpacing: AppTheme.spacingMd,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: templates.length,
                        itemBuilder: (context, index) {
                          final template = templates[index];
                          return _buildTemplateCard(template);
                        },
                      ),
                    ],
                  ),
                );
              }),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              decoration: BoxDecoration(
                color: AppTheme.getCardColor(context),
                border: Border(
                  top: BorderSide(
                    color: AppTheme.getBorderColor(context),
                    width: 1,
                  ),
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppTheme.borderRadiusLarge),
                  bottomRight: Radius.circular(AppTheme.borderRadiusLarge),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      text: widget.actionText,
                      onPressed: _selectedTemplate != null
                          ? () {
                              Navigator.pop(context);
                              widget.onTemplateSelected(_selectedTemplate!);
                            }
                          : null,
                      gradient: AppTheme.primaryGradient,
                      fullWidth: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateCard(InvoiceTemplate template) {
    final isSelected = _selectedTemplate?.id == template.id;
    final isDefault = template.isDefault;

    return GestureDetector(
      onTap: () {
        _onTemplateCardTap(template);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.getCardColor(context),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          border: Border.all(
            color: isSelected 
                ? AppTheme.primaryStart 
                : AppTheme.getBorderColor(context),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            // Template Preview
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: _getTemplateGradient(template.templateType),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.borderRadiusMedium),
                    topRight: Radius.circular(AppTheme.borderRadiusMedium),
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        _getTemplateIcon(template.templateType),
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    if (isDefault)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Default',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryStart,
                            ),
                          ),
                        ),
                      ),
                    if (isSelected)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: AppTheme.primaryStart,
                            size: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Template Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingSm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSm,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: AppTheme.getTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Text(
                        template.description,
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeXs,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTemplateCardTap(InvoiceTemplate template) {
    if (widget.invoice != null) {
      // Show preview option
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.borderRadiusLarge),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: AppTheme.getBorderColor(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: Column(
                  children: [
                    Text(
                      template.name,
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXl,
                        fontWeight: AppTheme.fontWeightBold,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingSm),
                    Text(
                      template.description,
                      style: TextStyle(
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.spacingXl),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TemplatePreviewScreen(
                                    template: template,
                                    invoice: widget.invoice!,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.visibility),
                            label: const Text('Preview'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingMd),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.pop(context);
                                widget.onTemplateSelected(template);
                              },
                              icon: const Icon(Icons.check, color: Colors.white),
                              label: Text(
                                widget.actionText,
                                style: const TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Direct selection for settings
      setState(() {
        _selectedTemplate = template;
      });
    }
  }

  LinearGradient _getTemplateGradient(String templateType) {
    switch (templateType) {
      case 'classic':
        return AppTheme.primaryGradient;
      case 'modern':
        return AppTheme.successGradient;
      case 'minimal':
        return const LinearGradient(
          colors: [Color(0xFF1a202c), Color(0xFF2d3748)],
        );
      case 'corporate':
        return AppTheme.secondaryGradient;
      default:
        return AppTheme.primaryGradient;
    }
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
}
