import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import '../../components/app_header.dart';
import '../../theme/app_theme.dart';
import '../../models/invoice_template.dart';
import '../../models/Invoice.dart';
import '../../services/pdf_service.dart';

class TemplatePreviewScreen extends StatefulWidget {
  final InvoiceTemplate template;
  final Invoice invoice;
  final bool showActionButtons;

  const TemplatePreviewScreen({
    Key? key,
    required this.template,
    required this.invoice,
    this.showActionButtons = true,
  }) : super(key: key);

  @override
  _TemplatePreviewScreenState createState() => _TemplatePreviewScreenState();
}

class _TemplatePreviewScreenState extends State<TemplatePreviewScreen> {
  late PdfService _pdfService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pdfService = Get.find<PdfService>();
    _loadPreview();
  }

  void _loadPreview() async {
    // Small delay to show loading state
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _downloadPdf() async {
    try {
      await _pdfService.downloadPdf(widget.invoice, widget.template);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice downloaded with ${widget.template.name} template'),
            backgroundColor: AppTheme.successStart,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download invoice: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _sharePdf() async {
    try {
      await _pdfService.sharePdf(widget.invoice, widget.template);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice shared with ${widget.template.name} template'),
            backgroundColor: AppTheme.successStart,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share invoice: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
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
              title: '${widget.template.name} Preview',
              showBackButton: true,
              onBackPressed: () => Navigator.pop(context),
              showThemeToggle: false,
              showProfile: false,
            ),
            
            // Preview Content - Full Screen
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Container(
                      width: double.infinity,
                      height: double.infinity,
                      margin: const EdgeInsets.all(AppTheme.spacingMd),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                        child: PdfPreview(
                          build: (format) => _pdfService.generateInvoicePdf(
                            widget.invoice,
                            widget.template,
                          ),
                          allowPrinting: false,
                          allowSharing: false,
                          canChangePageFormat: false,
                          canChangeOrientation: false,
                          canDebug: false,
                          useActions: false,
                          maxPageWidth: double.infinity,
                          pdfFileName: 'Invoice_${widget.invoice.invoiceNo}_${widget.template.name}.pdf',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
            ),
            
            // Bottom Action Bar
            if (widget.showActionButtons)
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
                ),
                child: Row(
                  children: [
                    // Download Button
                    Expanded(
                      child: Container(
                        height: 48,
                        margin: const EdgeInsets.only(right: AppTheme.spacingSm),
                        child: ElevatedButton.icon(
                          onPressed: _downloadPdf,
                          icon: const Icon(Icons.download, size: 20),
                          label: const Text('Download'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryStart,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ),
                    
                    // Share Button
                    Expanded(
                      child: Container(
                        height: 48,
                        margin: const EdgeInsets.only(left: AppTheme.spacingSm),
                        child: ElevatedButton.icon(
                          onPressed: _sharePdf,
                          icon: const Icon(Icons.share, size: 20),
                          label: const Text('Share'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.secondaryStart,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                            ),
                            elevation: 2,
                          ),
                        ),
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
}
